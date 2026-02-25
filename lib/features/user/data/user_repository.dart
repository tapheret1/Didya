import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import 'user_model.dart';

/// Riverpod provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

/// Stream the current logged-in user's Firestore profile
final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// Firestore-backed User Repository
class UserRepository {
  final CollectionReference<Map<String, dynamic>> _usersCol = FirebaseFirestore
      .instance
      .collection('users');

  /// Get user by uid
  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _usersCol.doc(uid).get();
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!, uid: doc.id);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ UserRepository.getUser error: $e');
      return null;
    }
  }

  /// Upsert (create or update) user profile
  /// H-01 FIX: Uses toClientMap() to exclude server-only fields
  Future<void> upsertUserProfile(UserModel user) async {
    try {
      await _usersCol
          .doc(user.uid)
          .set(user.toClientMap(), SetOptions(merge: true));
      if (kDebugMode) debugPrint('✅ User saved: ${user.uid}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ UserRepository.upsertUserProfile error: $e');
      }
      rethrow;
    }
  }

  /// Update specific fields
  /// NEW-03 FIX: Blocklist prevents accidental write of server-only fields
  Future<void> updateUserFields(String uid, Map<String, dynamic> fields) async {
    const blockedFields = {
      'isPremium',
      'premiumExpiresAt',
      'purchaseToken',
      'streak',
      'lastStreakAt',
    };
    fields.removeWhere((key, _) => blockedFields.contains(key));

    try {
      await _usersCol.doc(uid).update(fields);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ UserRepository.updateUserFields error: $e');
      rethrow;
    }
  }

  /// Update FCM token
  Future<void> updateFcmToken(String uid, String token) async {
    try {
      await _usersCol.doc(uid).update({'fcmToken': token});
      if (kDebugMode) debugPrint('📱 FCM token updated for $uid');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ UserRepository.updateFcmToken error: $e');
    }
  }

  // R-01: Streak is managed server-side by Cloud Function onTaskStatusChange.
  // Client cannot write 'streak' field directly (blocked by Firestore rules).
  // When a task status changes to 'done', the Cloud Function auto-increments
  // the recipient's streak. No client-side streak methods needed.

  /// Stream user changes (realtime)
  Stream<UserModel?> watchUser(String uid) {
    return _usersCol.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!, uid: doc.id);
    });
  }
}
