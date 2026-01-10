import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/l10n/app_strings.dart';


/// Service to communicate with native Android widget
/// Uses MethodChannel to save theme and trigger widget updates
class NativeWidgetService {
  static const _platform = MethodChannel('com.peganyx.didya/widget');

  /// Save theme index and trigger widget update
  static Future<void> setWidgetTheme(int themeIndex) async {
    try {
      await _platform.invokeMethod('saveTheme', {'themeIndex': themeIndex});
    } catch (e) {
      // Widget update may fail if no widgets added - this is OK
      if (kDebugMode) debugPrint('Widget theme update: $e');
    }
  }

  /// Push task payload to native widget (updates SharedPreferences + triggers refresh)
  /// [state]: 'idle' | 'active' | 'urgent' | 'feedback'
  /// [title]: Task content text
  /// [deadline]: ISO 8601 datetime string (for countdown)
  /// [senderName]: Who sent the task
  /// [avatarUrl]: Sender avatar URL
  static Future<void> setWidgetPayload({
    required String state,
    required String title,
    String? deadline,
    String? senderName,
    String? avatarUrl,
    int taskCount = 0,
  }) async {
    try {
      final payload = jsonEncode({
        'state': state,
        'title': title,
        if (deadline != null) 'deadline': deadline,
        if (senderName != null) 'senderName': senderName,
        if (senderName != null) 'subtitle': SG.fromSenderName(senderName),
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        'taskCount': taskCount,
      });
      await _platform.invokeMethod('savePayload', {'payload': payload});
      if (kDebugMode) debugPrint('✅ Widget payload pushed: $state — $title');
    } catch (e) {
      if (kDebugMode) debugPrint('Widget payload update: $e');
    }
  }

  /// Clear widget payload (back to idle state)
  static Future<void> clearWidgetPayload() async {
    await setWidgetPayload(state: 'idle', title: SG.allTasksDone);
  }

  /// Request the system to pin a Didya widget to the home screen
  /// Returns true if the request was sent, false if not supported
  static Future<bool> requestPinWidget() async {
    try {
      final result = await _platform.invokeMethod<bool>('requestPinWidget');
      return result ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('Widget pin request: $e');
      return false;
    }
  }

  /// Trigger widget update without changing theme
  static Future<void> updateWidgets() async {
    try {
      await _platform.invokeMethod('updateWidgets');
    } catch (e) {
      if (kDebugMode) debugPrint('Widget update: $e');
    }
  }

  /// Switch the app launcher icon to a seasonal variant
  /// [season]: 'default', 'valentine', 'tet', 'summer'
  static Future<void> setSeasonalIcon(String season) async {
    try {
      await _platform.invokeMethod('setSeasonalIcon', {'season': season});
      if (kDebugMode) debugPrint('🎨 Launcher icon switched to: $season');
    } catch (e) {
      if (kDebugMode) debugPrint('Seasonal icon switch: $e');
    }
  }

  /// Auto-detect the current season and apply the matching icon.
  /// Each holiday shows for 3 days: day before + day of + day after.
  /// Call this on app startup.
  static Future<void> checkAndApplySeasonalIcon() async {
    final now = DateTime.now();
    final month = now.month;
    final day = now.day;

    String season = 'default';

    // --- International Holidays ---
    // Tết Dương Lịch / New Year: Jan 1 (Dec 31 - Jan 2)
    if ((month == 12 && day >= 31) || (month == 1 && day <= 2)) {
      season = 'tet';
    }
    // Valentine: Feb 14 (Feb 13-15)
    else if (month == 2 && day >= 13 && day <= 15) {
      season = 'valentine';
    }
    // Quốc tế Phụ nữ / Women's Day: Mar 8 (Mar 7-9)
    else if (month == 3 && day >= 7 && day <= 9) {
      season = 'easter'; // spring/flower theme
    }
    // Easter: ~Apr 20 (Apr 19-21)
    else if (month == 4 && day >= 19 && day <= 21) {
      season = 'easter';
    }
    // Quốc tế Thiếu nhi / Children's Day: Jun 1 (May 31 - Jun 2)
    else if ((month == 5 && day >= 31) || (month == 6 && day <= 2)) {
      season = 'summer';
    }
    // Halloween: Oct 31 (Oct 30 - Nov 1)
    else if ((month == 10 && day >= 30) || (month == 11 && day <= 1)) {
      season = 'halloween';
    }
    // Thanksgiving: ~Nov 27 (Nov 26-28)
    else if (month == 11 && day >= 26 && day <= 28) {
      season = 'halloween'; // autumn theme
    }
    // Christmas: Dec 25 (Dec 24-26)
    else if (month == 12 && day >= 24 && day <= 26) {
      season = 'christmas';
    }
    // --- Vietnamese Holidays ---
    // Tết Nguyên Đán: ~Jan 29 (Jan 28 - Jan 30, approx lunar)
    else if (month == 1 && day >= 28 && day <= 30) {
      season = 'tet';
    }
    // Giải phóng miền Nam: Apr 30 (Apr 29 - May 1)
    else if ((month == 4 && day >= 29) || (month == 5 && day <= 1)) {
      season = 'tet'; // patriotic theme
    }
    // Quốc tế Lao động: May 1 (Apr 30 - May 2) — overlaps above
    // Sinh nhật Bác Hồ: May 19 (May 18-20)
    else if (month == 5 && day >= 18 && day <= 20) {
      season = 'tet';
    }
    // Quốc khánh VN: Sep 2 (Sep 1-3)
    else if (month == 9 && day >= 1 && day <= 3) {
      season = 'tet';
    }
    // Ngày Phụ nữ VN: Oct 20 (Oct 19-21)
    else if (month == 10 && day >= 19 && day <= 21) {
      season = 'easter'; // flower theme
    }
    // Ngày Nhà giáo VN: Nov 20 (Nov 19-21)
    else if (month == 11 && day >= 19 && day <= 21) {
      season = 'easter';
    }

    // Only switch icon if season actually changed (avoid process kill)
    final prefs = await SharedPreferences.getInstance();
    final currentSeason = prefs.getString('current_seasonal_icon') ?? '';
    if (currentSeason == season) {
      if (kDebugMode) debugPrint('🎨 Seasonal icon already set to: $season — skipping');
      return;
    }

    await setSeasonalIcon(season);
    await prefs.setString('current_seasonal_icon', season);
  }
}
