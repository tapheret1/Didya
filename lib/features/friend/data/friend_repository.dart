import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'friend_model.dart';
import '../../../core/l10n/app_strings.dart';

/// Riverpod provider
final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepository();
});

/// Friends list stream provider — enriches with live avatars from user docs
final friendsListProvider = StreamProvider.family<List<FriendModel>, String>((
  ref,
  uid,
) {
  final repo = ref.watch(friendRepositoryProvider);
  final db = FirebaseFirestore.instance;

  return repo.watchFriends(uid).asyncMap((friends) async {
    // Enrich friends with live avatars — parallelized to avoid N+1 latency
    final enriched = await Future.wait(
      friends.map((friend) async {
        try {
          // R-02 FIX: Read from publicProfiles first (no PII leak)
          String? liveAvatar;
          final publicDoc =
              await db.collection('publicProfiles').doc(friend.friendUid).get();
          liveAvatar = publicDoc.data()?['avatarUrl'] as String?;

          // Fallback: read from users collection if publicProfiles has no avatar
          if (liveAvatar == null || liveAvatar.isEmpty) {
            final userDoc =
                await db.collection('users').doc(friend.friendUid).get();
            liveAvatar = userDoc.data()?['avatarUrl'] as String?;
          }

          if (liveAvatar != null &&
              liveAvatar.isNotEmpty &&
              liveAvatar != friend.avatarUrl) {
            return FriendModel(
              friendUid: friend.friendUid,
              displayName: friend.displayName,
              avatarUrl: liveAvatar,
              addedAt: friend.addedAt,
            );
          }
          return friend;
        } catch (_) {
          return friend;
        }
      }),
    );
    return enriched;
  });
});

/// Firestore-backed Friend Repository
class FriendRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Get friends subcollection reference
  CollectionReference<Map<String, dynamic>> _friendsCol(String uid) =>
      _db.collection('friends').doc(uid).collection('items');

  /// Get invites collection reference
  CollectionReference<Map<String, dynamic>> get _invitesCol =>
      _db.collection('invites');

  // ==================== FRIENDS ====================

  /// List all friends
  Future<List<FriendModel>> listFriends(String uid) async {
    try {
      final snapshot = await _friendsCol(uid).get();
      return snapshot.docs
          .map((doc) => FriendModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ FriendRepository.listFriends error: $e');
      return [];
    }
  }

  /// Stream friends (realtime)
  Stream<List<FriendModel>> watchFriends(String uid) {
    return _friendsCol(uid).snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map((doc) => FriendModel.fromMap(doc.data(), id: doc.id))
              .toList(),
    );
  }

  /// Add friend (both directions) using WriteBatch
  Future<void> addFriend({
    required String myUid,
    required String myName,
    String? myAvatar,
    required String friendUid,
    required String friendName,
    String? friendAvatar,
  }) async {
    final now = DateTime.now();
    final batch = _db.batch();

    // Add friend to my list
    batch.set(
      _friendsCol(myUid).doc(friendUid),
      FriendModel(
        friendUid: friendUid,
        displayName: friendName,
        avatarUrl: friendAvatar,
        addedAt: now,
      ).toMap(),
    );

    // Add me to friend's list
    batch.set(
      _friendsCol(friendUid).doc(myUid),
      FriendModel(
        friendUid: myUid,
        displayName: myName,
        avatarUrl: myAvatar,
        addedAt: now,
      ).toMap(),
    );

    await batch.commit();
    if (kDebugMode) debugPrint('Friend added: $myUid <-> $friendUid');

    // Notify the friend that you added them
    try {
      await _db.collection('notifications').add({
        'recipientId': friendUid,
        'type': 'friend_added',
        'title': SG.friendAddedSuccess,
        'body': SG.canceledFriendNotif(myName),
        'senderId': myUid,
        'senderName': myName,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      if (kDebugMode) debugPrint('Friend notification sent to $friendUid');
    } catch (notifErr) {
      if (kDebugMode) {
        debugPrint('Failed to send friend notification: $notifErr');
      }
    }
  }

  /// Remove friend (both directions), delete tasks between them, and notify
  /// NEW-01 FIX: Notify BEFORE deleting friendship so areFriends() rule passes
  Future<void> removeFriend(
    String myUid,
    String friendUid, {
    String? myName,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('🗑️ removeFriend: myUid=$myUid, friendUid=$friendUid');
      }

      // 1) Notify the unfriended person FIRST (areFriends() still true)
      final senderName = myName ?? SG.someone;
      try {
        await _db.collection('notifications').add({
          'recipientId': friendUid,
          'type': 'unfriend',
          'title': SG.unfriend,
          'body': SG.canceledFriendNotif(senderName),
          'senderId': myUid,
          'senderName': senderName,
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });
        if (kDebugMode) {
          debugPrint('📢 Unfriend notification sent to $friendUid');
        }
      } catch (notifErr) {
        // Non-fatal: continue with unfriending even if notification fails
        if (kDebugMode) {
          debugPrint('⚠️ Unfriend notification failed (non-fatal): $notifErr');
        }
      }

      // 2) Delete friend relationship both directions
      final batch = _db.batch();
      batch.delete(_friendsCol(myUid).doc(friendUid));
      batch.delete(_friendsCol(friendUid).doc(myUid));
      await batch.commit();
      if (kDebugMode) debugPrint('✅ Friend docs deleted');

      // 3) Delete all tasks between these two users
      await _deleteTasksBetween(myUid, friendUid);

      if (kDebugMode) {
        debugPrint('✅ Friend removed + tasks cleaned: $myUid ↔ $friendUid');
      }
    } catch (e, stack) {
      if (kDebugMode) debugPrint('❌ removeFriend error: $e');
      if (kDebugMode) debugPrint('❌ Stack: $stack');
      rethrow;
    }
  }

  /// Delete all tasks where A→B or B→A
  /// Note: Firestore rules only allow the sender to delete tasks.
  /// Tasks where the other user is the sender may fail — this is expected.
  Future<void> _deleteTasksBetween(String uidA, String uidB) async {
    final tasksCol = _db.collection('tasks');

    // Tasks from A to B (A can delete as sender)
    final q1 =
        await tasksCol
            .where('senderId', isEqualTo: uidA)
            .where('recipientId', isEqualTo: uidB)
            .get();

    // Tasks from B to A (A cannot delete — B is sender)
    // Still query for awareness/logging, but batch may fail for these
    final q2 =
        await tasksCol
            .where('senderId', isEqualTo: uidB)
            .where('recipientId', isEqualTo: uidA)
            .get();

    final allDocs = [...q1.docs, ...q2.docs];
    if (allDocs.isEmpty) {
      if (kDebugMode) debugPrint('📋 No tasks to clean up');
      return;
    }

    // H-04 FIX: Try-catch to handle permission errors gracefully
    // Firestore batch limited to 500 writes
    for (var i = 0; i < allDocs.length; i += 500) {
      final chunk = allDocs.skip(i).take(500);
      final batch = _db.batch();
      for (final doc in chunk) {
        batch.delete(doc.reference);
      }
      try {
        await batch.commit();
      } catch (e) {
        // Some deletes may fail due to Firestore rules (only sender can delete)
        if (kDebugMode) {
          debugPrint(
            '⚠️ Batch delete partially failed (expected for non-sender tasks): $e',
          );
        }
      }
    }
    if (kDebugMode) {
      debugPrint('🗑️ Deleted ${allDocs.length} tasks between $uidA ↔ $uidB');
    }
  }

  // ==================== INVITES ====================

  /// Generate 8-char invite code (increased for brute-force resistance)
  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Create invite link
  Future<String> createInviteLink({
    required String senderUid,
    required String senderName,
  }) async {
    final code = _generateCode();
    final now = DateTime.now();

    final invite = InviteModel(
      code: code,
      senderUid: senderUid,
      senderName: senderName,
      createdAt: now,
      expiresAt: now.add(const Duration(days: 7)),
    );

    await _invitesCol.doc(code).set(invite.toMap());
    if (kDebugMode) debugPrint('✅ Invite created: $code');
    return code;
  }

  /// Save invite
  Future<void> saveInvite(InviteModel invite) async {
    await _invitesCol.doc(invite.code).set(invite.toMap());
  }

  /// Get invite by code
  Future<InviteModel?> getInvite(String code) async {
    try {
      final doc = await _invitesCol.doc(code.toUpperCase()).get();
      if (!doc.exists || doc.data() == null) return null;
      return InviteModel.fromMap(doc.data()!, code: doc.id);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ FriendRepository.getInvite error: $e');
      return null;
    }
  }

  /// Accept friend invite
  Future<bool> acceptFriend({
    required String code,
    required String myUid,
    required String myName,
    String? myAvatar,
  }) async {
    try {
      final invite = await getInvite(code);
      if (invite == null || invite.isExpired || invite.isUsed) {
        return false;
      }

      // Don't allow self-add
      if (invite.senderUid == myUid) return false;

      final now = DateTime.now();

      // Step 1: Add sender to MY friends list (rule: auth.uid == uid ✅)
      await _friendsCol(myUid)
          .doc(invite.senderUid)
          .set(
            FriendModel(
              friendUid: invite.senderUid,
              displayName: invite.senderName,
              addedAt: now,
            ).toMap(),
          );

      // Step 2: Add ME to sender's friends list
      // Rule: auth.uid == friendUid && exists(friends/myUid/items/senderUid) ✅
      // (Step 1 created that entry, so bilateral check passes)
      await _friendsCol(invite.senderUid)
          .doc(myUid)
          .set(
            FriendModel(
              friendUid: myUid,
              displayName: myName,
              avatarUrl: myAvatar,
              addedAt: now,
            ).toMap(),
          );

      // Step 3: Mark invite as used
      await _invitesCol.doc(code.toUpperCase()).update({'usedBy': myUid});

      if (kDebugMode) debugPrint('✅ Friend invite accepted: $code');
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ FriendRepository.acceptFriend error: $e');
      return false;
    }
  }
}
