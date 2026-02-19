import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';


/// Holds draft reminder data as user moves through the creation flow.
/// SelectRecipient → CreateReminder → TimePicker → ConfirmSend
class ReminderDraft {
  final String? recipientId;
  final String? recipientName;
  final String? content;
  final String? template;
  final String? sticker;
  final String backgroundColor;
  final String fontFamily;
  final bool sendNow;
  final DateTime? scheduledAt;
  final DateTime? deadline;
  final String? recurringRule;

  const ReminderDraft({
    this.recipientId,
    this.recipientName,
    this.content,
    this.template,
    this.sticker,
    this.backgroundColor = '#F9F506',
    this.fontFamily = 'default',
    this.sendNow = true,
    this.scheduledAt,
    this.deadline,
    this.recurringRule,
  });

  ReminderDraft copyWith({
    String? recipientId,
    String? recipientName,
    String? content,
    String? template,
    String? sticker,
    String? backgroundColor,
    String? fontFamily,
    bool? sendNow,
    DateTime? scheduledAt,
    DateTime? deadline,
    String? recurringRule,
    bool clearScheduledAt = false,
    bool clearDeadline = false,
    bool clearSticker = false,
    bool clearRecurringRule = false,
  }) {
    return ReminderDraft(
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      content: content ?? this.content,
      template: template ?? this.template,
      sticker: clearSticker ? null : (sticker ?? this.sticker),
      backgroundColor: backgroundColor ?? this.backgroundColor,
      fontFamily: fontFamily ?? this.fontFamily,
      sendNow: sendNow ?? this.sendNow,
      scheduledAt: clearScheduledAt ? null : (scheduledAt ?? this.scheduledAt),
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      recurringRule:
          clearRecurringRule ? null : (recurringRule ?? this.recurringRule),
    );
  }

  /// Formatted send time for display
  String get sendTimeDisplay {
    if (sendNow || scheduledAt == null) return SG.rightNow;
    final h = scheduledAt!.hour.toString().padLeft(2, '0');
    final m = scheduledAt!.minute.toString().padLeft(2, '0');
    final now = DateTime.now();
    if (scheduledAt!.day == now.day &&
        scheduledAt!.month == now.month &&
        scheduledAt!.year == now.year) {
      return SG.todayAtTime('$h:$m');
    }
    if (scheduledAt!.difference(now).inDays == 1 ||
        (scheduledAt!.day == now.day + 1)) {
      return SG.tomorrowAtTime('$h:$m');
    }
    return '$h:$m ${scheduledAt!.day}/${scheduledAt!.month}';
  }

  /// Formatted deadline for display
  String get deadlineDisplay {
    if (deadline == null) return SG.noLimit;
    final h = deadline!.hour.toString().padLeft(2, '0');
    final m = deadline!.minute.toString().padLeft(2, '0');
    final now = DateTime.now();
    final diff = deadline!.difference(now);
    if (diff.inMinutes <= 30) return SG.in30min;
    if (diff.inMinutes <= 60) return SG.in1hour;
    if (deadline!.day == now.day) return SG.todayAtTime('$h:$m');
    if (deadline!.day == now.day + 1) return SG.tomorrowAtTime('$h:$m');
    return '$h:$m ${deadline!.day}/${deadline!.month}';
  }
}

/// Notifier to manage draft state
class ReminderDraftNotifier extends StateNotifier<ReminderDraft> {
  ReminderDraftNotifier() : super(const ReminderDraft());

  void setRecipient(String id, String name) {
    state = state.copyWith(recipientId: id, recipientName: name);
  }

  void setContent(String content) {
    state = state.copyWith(content: content);
  }

  void setTemplate(String template) {
    state = state.copyWith(template: template);
  }

  void setBackgroundColor(String color) {
    state = state.copyWith(backgroundColor: color);
  }

  void setSendNow(bool sendNow) {
    state = state.copyWith(sendNow: sendNow, clearScheduledAt: sendNow);
  }

  void setScheduledAt(DateTime scheduledAt) {
    state = state.copyWith(scheduledAt: scheduledAt, sendNow: false);
  }

  void setFontFamily(String fontFamily) {
    state = state.copyWith(fontFamily: fontFamily);
  }

  void setSticker(String? sticker) {
    if (sticker == null) {
      state = state.copyWith(clearSticker: true);
    } else {
      state = state.copyWith(sticker: sticker);
    }
  }

  void setDeadline(DateTime deadline) {
    state = state.copyWith(deadline: deadline);
  }

  void setRecurringRule(String? rule) {
    if (rule == null) {
      state = state.copyWith(clearRecurringRule: true);
    } else {
      state = state.copyWith(recurringRule: rule);
    }
  }

  void reset() {
    state = const ReminderDraft();
  }
}

/// Provider
final reminderDraftProvider =
    StateNotifierProvider<ReminderDraftNotifier, ReminderDraft>(
      (ref) => ReminderDraftNotifier(),
    );
