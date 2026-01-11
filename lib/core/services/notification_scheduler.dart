import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'anniversary_service.dart';
import '../../core/l10n/app_strings.dart';

/// Riverpod provider
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return NotificationScheduler();
});

/// Schedules local notifications for:
/// 1) Task deadline reminders (15 min before)
/// 2) Vietnamese holiday reminders (1 day before)
class NotificationScheduler {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Must be called once at app start (after MessagingService.initialize)
  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

    // Create notification channels
    final androidPlugin =
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'didya_deadline',
        SG.deadlineReminder,
        description: SG.deadlineChannelDesc,
        importance: Importance.high,
        playSound: true,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'didya_holidays',
        SG.holidayChannel,
        description: SG.holidayChannelDesc,
        importance: Importance.defaultImportance,
        playSound: true,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'didya_anniversary',
        SG.anniversaryChannel,
        description: SG.anniversaryChannelDesc,
        importance: Importance.high,
        playSound: true,
      ),
    );

    _initialized = true;
    if (kDebugMode) debugPrint('✅ NotificationScheduler initialized');

    // Schedule holiday notifications on every app launch
    await scheduleHolidayNotifications();

    // Schedule anniversary notifications
    await AnniversaryService().scheduleNotifications();
  }

  // ─── DEADLINE REMINDER ────────────────────────────────────

  /// Schedule a notification before [deadline] based on user's settings.
  /// Reads `setting_reminder` (bool) and `setting_reminder_time` (String)
  /// from SharedPreferences. Options: '15 phút', '30 phút', '1 giờ', '2 giờ'.
  /// [taskId] is used as notification ID (hashed).
  Future<void> scheduleDeadlineReminder({
    required String taskId,
    required String taskTitle,
    required String senderName,
    required DateTime deadline,
  }) async {
    if (kDebugMode) {
      debugPrint(
        '🔔 [DEADLINE] scheduleDeadlineReminder called:'
        ' task="$taskTitle", deadline=$deadline, sender=$senderName',
      );
    }

    // Read user settings
    final prefs = await SharedPreferences.getInstance();
    final reminderEnabled = prefs.getBool('setting_reminder') ?? true;
    final reminderTimeSetting =
        prefs.getString('setting_reminder_time') ?? '30 phút';

    if (kDebugMode) {
      debugPrint(
        '🔔 [DEADLINE] Settings: enabled=$reminderEnabled, time=$reminderTimeSetting',
      );
    }

    if (!reminderEnabled) {
      if (kDebugMode) {
        debugPrint(
          '🔕 [DEADLINE] Reminder disabled in settings — skipping "$taskTitle"',
        );
      }
      return;
    }

    // Parse the chosen time into a Duration
    final Duration reminderOffset;
    switch (reminderTimeSetting) {
      case '15 phút':
        reminderOffset = const Duration(minutes: 15);
        break;
      case '30 phút':
        reminderOffset = const Duration(minutes: 30);
        break;
      case '1 giờ':
        reminderOffset = const Duration(hours: 1);
        break;
      case '2 giờ':
        reminderOffset = const Duration(hours: 2);
        break;
      default:
        reminderOffset = Duration(minutes: 30);
    }

    final reminderTime = deadline.subtract(reminderOffset);
    if (kDebugMode) {
      debugPrint(
        '🔔 [DEADLINE] Reminder time calculated: $reminderTime (now=${DateTime.now()})',
      );
    }

    // Don't schedule if reminder time is already in the past
    if (reminderTime.isBefore(DateTime.now())) {
      if (kDebugMode) {
        debugPrint(
          '⏭️ [DEADLINE] SKIPPED "$taskTitle" — reminder time $reminderTime is already past',
        );
      }
      return;
    }

    final label = reminderTimeSetting;
    final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);
    final notifId = taskId.hashCode.abs() % 2147483647; // M-06: full int range

    if (kDebugMode) {
      debugPrint(
        '🔔 [DEADLINE] Scheduling notifId=$notifId at $scheduledDate ($label before deadline)',
      );
    }

    try {
      await _plugin.zonedSchedule(
        id: notifId,
        title: SG.deadlineRemaining(label),
        body: SG.senderReminds(senderName, taskTitle),
        scheduledDate: scheduledDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'didya_deadline',
            SG.deadlineReminder,
            channelDescription: SG.deadlineChannelDescVar(label),
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      if (kDebugMode) {
        debugPrint(
          '✅ [DEADLINE] Successfully scheduled: "$taskTitle" at $scheduledDate',
        );
      }
    } catch (e, stack) {
      if (kDebugMode) {
        debugPrint('❌ [DEADLINE] FAILED to schedule "$taskTitle": $e');
      }
      if (kDebugMode) debugPrint('❌ [DEADLINE] Stack: $stack');
    }
  }

  /// Cancel a previously scheduled deadline reminder
  Future<void> cancelDeadlineReminder(String taskId) async {
    final notifId =
        taskId.hashCode.abs() % 2147483647; // M-06: match schedule ID
    await _plugin.cancel(id: notifId);
    if (kDebugMode) {
      debugPrint('🗑️ Cancelled deadline reminder for task $taskId');
    }
  }

  // ─── HOLIDAY REMINDERS ────────────────────────────────────

  /// Vietnamese holidays (solar + approximate lunar-converted dates)
  static List<_Holiday> get _holidays {
    final now = DateTime.now();
    final year = now.year;
    return [
      // Solar holidays
      _Holiday('Tết Dương Lịch 🎉', DateTime(year, 1, 1)),
      _Holiday('Ngày Giải phóng miền Nam 🇻🇳', DateTime(year, 4, 30)),
      _Holiday('Ngày Quốc tế Lao động 💪', DateTime(year, 5, 1)),
      _Holiday('Quốc Khánh 🇻🇳', DateTime(year, 9, 2)),
      _Holiday('Giáng Sinh 🎄', DateTime(year, 12, 25)),
      _Holiday('Ngày Phụ nữ Việt Nam 🌸', DateTime(year, 10, 20)),
      _Holiday('Ngày Nhà giáo Việt Nam 📚', DateTime(year, 11, 20)),
      _Holiday('Ngày Valentine 💕', DateTime(year, 2, 14)),
      _Holiday('Ngày Quốc tế Phụ nữ 🌷', DateTime(year, 3, 8)),
      _Holiday('Halloween 🎃', DateTime(year, 10, 31)),

      // Next year too (for Dec notifications about Jan)
      _Holiday('Tết Dương Lịch 🎉', DateTime(year + 1, 1, 1)),

      // Approximate Lunar holidays (Tết Nguyên Đán) — update yearly
      if (year == 2025) _Holiday('Tết Nguyên Đán 🧧', DateTime(2025, 1, 29)),
      if (year == 2026) _Holiday('Tết Nguyên Đán 🧧', DateTime(2026, 2, 17)),
      if (year == 2027) _Holiday('Tết Nguyên Đán 🧧', DateTime(2027, 2, 6)),

      // Mid-Autumn (Rằm tháng 8 AL)
      if (year == 2025) _Holiday('Tết Trung Thu 🏮', DateTime(2025, 10, 6)),
      if (year == 2026) _Holiday('Tết Trung Thu 🏮', DateTime(2026, 9, 25)),
      if (year == 2027) _Holiday('Tết Trung Thu 🏮', DateTime(2027, 9, 15)),
    ];
  }

  /// Schedule notifications 1 day before each upcoming holiday
  Future<void> scheduleHolidayNotifications() async {
    final now = DateTime.now();
    int scheduled = 0;

    for (final h in _holidays) {
      // Notify 1 day before, at 9:00 AM
      final notifyAt = DateTime(h.date.year, h.date.month, h.date.day - 1, 9);
      if (notifyAt.isBefore(now)) continue; // skip past holidays

      final scheduledDate = tz.TZDateTime.from(notifyAt, tz.local);
      final notifId =
          (h.name.hashCode ^ h.date.hashCode).abs() % 100000 + 100000;

      await _plugin.zonedSchedule(
        id: notifId,
        title: SG.tomorrowIsHoliday(h.name),
        body: SG.sendLoveReminder(),
        scheduledDate: scheduledDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'didya_holidays',
            SG.holidayChannel,
            channelDescription: SG.holidayChannelDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      scheduled++;
    }

    if (kDebugMode) debugPrint('🎌 Scheduled $scheduled holiday notifications');
  }

  // ─── ANNIVERSARY REMINDERS ─────────────────────────────────

  /// Schedule a notification 1 day before an anniversary date, at 9:00 AM
  Future<void> scheduleAnniversaryReminder({
    required int id,
    required String label,
    required DateTime annDate,
  }) async {
    // Notify 1 day before, at 9:00 AM
    final notifyAt = DateTime(annDate.year, annDate.month, annDate.day - 1, 9);
    if (notifyAt.isBefore(DateTime.now())) return;

    final scheduledDate = tz.TZDateTime.from(notifyAt, tz.local);

    await _plugin.zonedSchedule(
      id: id,
      title: SG.tomorrowIsAnniversary(label),
      body: SG.dontForgetReminder(),
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'didya_anniversary',
          SG.anniversaryChannel,
          channelDescription: SG.anniversaryChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    if (kDebugMode) {
      debugPrint(
        '💕 Scheduled anniversary reminder: "$label" at $scheduledDate',
      );
    }
  }
}

class _Holiday {
  final String name;
  final DateTime date;
  const _Holiday(this.name, this.date);
}
