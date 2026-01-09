import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_scheduler.dart';

/// Riverpod provider
final anniversaryServiceProvider = Provider<AnniversaryService>((ref) {
  return AnniversaryService();
});

/// Manages user-defined anniversary dates with 1-day-before reminders
/// Free: max 3, Premium: unlimited
///
/// Data is persisted **both** in Firestore (source of truth) and
/// SharedPreferences (offline cache).
class AnniversaryService {
  static const _localKey = 'anniversary_dates';
  static const maxFreeAnniversaries = 3;

  final _firestore = FirebaseFirestore.instance;

  // ─── FIRESTORE helpers ──────────────────────────────────

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  /// Write the full list to Firestore `users/{uid}.anniversaries`
  Future<void> _syncToFirestore(String uid, List<Anniversary> list) async {
    try {
      await _userDoc(uid).set({
        'anniversaries': list.map((a) => a.toMap()).toList(),
      }, SetOptions(merge: true));
      if (kDebugMode) debugPrint('💕 Anniversaries synced to Firestore ($uid)');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Anniversary Firestore sync error: $e');
    }
  }

  /// Read from Firestore; returns null when the field doesn't exist yet
  Future<List<Anniversary>?> _readFromFirestore(String uid) async {
    try {
      final doc = await _userDoc(uid).get();
      final data = doc.data();
      if (data == null || !data.containsKey('anniversaries')) return null;
      final raw = data['anniversaries'] as List<dynamic>;
      return raw
          .map((e) => Anniversary.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Anniversary Firestore read error: $e');
      return null;
    }
  }

  // ─── LOCAL cache helpers ────────────────────────────────

  Future<List<Anniversary>> _readLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_localKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Anniversary.fromMap(e)).toList();
  }

  Future<void> _saveLocal(List<Anniversary> list) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_localKey, json);
  }

  // ─── PUBLIC API ─────────────────────────────────────────

  /// Get all saved anniversaries.
  /// When [uid] is provided the method first tries Firestore (source of truth)
  /// and falls back to the local cache when offline.
  Future<List<Anniversary>> getAll({String? uid}) async {
    if (uid != null) {
      final remote = await _readFromFirestore(uid);
      if (remote != null) {
        // Refresh local cache with the cloud version
        await _saveLocal(remote);
        return remote;
      }
    }
    // Offline or no uid — use local cache
    return _readLocal();
  }

  /// Add a new anniversary (free: max 3, premium: unlimited).
  /// When [uid] is provided the list is also synced to Firestore.
  Future<bool> add(
    Anniversary ann, {
    bool isPremium = false,
    String? uid,
  }) async {
    final all = await getAll(uid: uid);
    if (!isPremium && all.length >= maxFreeAnniversaries) return false;
    all.add(ann);
    await _saveLocal(all);
    if (uid != null) await _syncToFirestore(uid, all);
    await scheduleNotifications();
    return true;
  }

  /// Remove anniversary by index.
  /// When [uid] is provided the list is also synced to Firestore.
  Future<void> remove(int index, {String? uid}) async {
    final all = await getAll(uid: uid);
    if (index < 0 || index >= all.length) return;
    all.removeAt(index);
    await _saveLocal(all);
    if (uid != null) await _syncToFirestore(uid, all);
    await scheduleNotifications();
  }

  /// Schedule local notifications 1 day before each anniversary
  Future<void> scheduleNotifications() async {
    final all = await _readLocal();
    final scheduler = NotificationScheduler();
    final now = DateTime.now();

    for (int i = 0; i < all.length; i++) {
      final ann = all[i];
      // This year's anniversary
      var annDate = DateTime(now.year, ann.month, ann.day);
      // If already passed this year, schedule for next year
      if (annDate.isBefore(now)) {
        annDate = DateTime(now.year + 1, ann.month, ann.day);
      }

      await scheduler.scheduleAnniversaryReminder(
        id: 200000 + i,
        label: ann.label,
        annDate: annDate,
      );
    }
    if (kDebugMode) debugPrint('💕 Scheduled ${all.length} anniversary notifications');
  }
}

class Anniversary {
  final String label;
  final int month;
  final int day;

  const Anniversary({
    required this.label,
    required this.month,
    required this.day,
  });

  factory Anniversary.fromMap(Map<String, dynamic> m) {
    return Anniversary(
      label: m['label'] ?? '',
      month: m['month'] ?? 1,
      day: m['day'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() => {'label': label, 'month': month, 'day': day};

  String get displayDate =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}';
}
