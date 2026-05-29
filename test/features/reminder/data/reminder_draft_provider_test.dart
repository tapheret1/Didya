import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/reminder/data/reminder_draft_provider.dart';

void main() {
  group('ReminderDraft', () {
    test('default constructor values', () {
      const draft = ReminderDraft();
      expect(draft.recipientId, isNull);
      expect(draft.recipientName, isNull);
      expect(draft.content, isNull);
      expect(draft.template, isNull);
      expect(draft.sticker, isNull);
      expect(draft.backgroundColor, '#F9F506');
      expect(draft.fontFamily, 'default');
      expect(draft.sendNow, isTrue);
      expect(draft.scheduledAt, isNull);
      expect(draft.deadline, isNull);
      expect(draft.recurringRule, isNull);
    });

    test('copyWith overrides specified fields', () {
      const draft = ReminderDraft();
      final updated = draft.copyWith(
        recipientId: 'user1',
        recipientName: 'Alice',
        content: 'Take medicine',
        backgroundColor: '#FF0000',
      );
      expect(updated.recipientId, 'user1');
      expect(updated.recipientName, 'Alice');
      expect(updated.content, 'Take medicine');
      expect(updated.backgroundColor, '#FF0000');
      // Unchanged
      expect(updated.fontFamily, 'default');
      expect(updated.sendNow, isTrue);
    });

    test('copyWith with clearScheduledAt clears scheduledAt', () {
      final draft = const ReminderDraft().copyWith(
        scheduledAt: DateTime(2025, 1, 1, 10, 0),
      );
      expect(draft.scheduledAt, isNotNull);

      final cleared = draft.copyWith(clearScheduledAt: true);
      expect(cleared.scheduledAt, isNull);
    });

    test('copyWith with clearDeadline clears deadline', () {
      final draft = const ReminderDraft().copyWith(
        deadline: DateTime(2025, 1, 1, 18, 0),
      );
      expect(draft.deadline, isNotNull);

      final cleared = draft.copyWith(clearDeadline: true);
      expect(cleared.deadline, isNull);
    });

    test('copyWith with clearSticker clears sticker', () {
      final draft = const ReminderDraft().copyWith(sticker: '🎉');
      expect(draft.sticker, '🎉');

      final cleared = draft.copyWith(clearSticker: true);
      expect(cleared.sticker, isNull);
    });

    test('copyWith with clearRecurringRule clears rule', () {
      final draft = const ReminderDraft().copyWith(recurringRule: 'daily');
      expect(draft.recurringRule, 'daily');

      final cleared = draft.copyWith(clearRecurringRule: true);
      expect(cleared.recurringRule, isNull);
    });
  });

  group('ReminderDraftNotifier', () {
    late ReminderDraftNotifier notifier;

    setUp(() {
      notifier = ReminderDraftNotifier();
    });

    test('initial state is empty draft', () {
      expect(notifier.state.recipientId, isNull);
      expect(notifier.state.content, isNull);
      expect(notifier.state.sendNow, isTrue);
    });

    test('setRecipient updates recipientId and name', () {
      notifier.setRecipient('user1', 'Alice');
      expect(notifier.state.recipientId, 'user1');
      expect(notifier.state.recipientName, 'Alice');
    });

    test('setContent updates content', () {
      notifier.setContent('Drink water');
      expect(notifier.state.content, 'Drink water');
    });

    test('setTemplate updates template', () {
      notifier.setTemplate('daily');
      expect(notifier.state.template, 'daily');
    });

    test('setBackgroundColor updates background', () {
      notifier.setBackgroundColor('#00FF00');
      expect(notifier.state.backgroundColor, '#00FF00');
    });

    test('setSendNow true clears scheduledAt', () {
      notifier.setScheduledAt(DateTime(2025, 1, 1));
      notifier.setSendNow(true);
      expect(notifier.state.sendNow, isTrue);
      expect(notifier.state.scheduledAt, isNull);
    });

    test('setScheduledAt sets sendNow to false', () {
      final time = DateTime(2025, 6, 15, 10, 0);
      notifier.setScheduledAt(time);
      expect(notifier.state.sendNow, isFalse);
      expect(notifier.state.scheduledAt, time);
    });

    test('setFontFamily updates font', () {
      notifier.setFontFamily('handwritten');
      expect(notifier.state.fontFamily, 'handwritten');
    });

    test('setSticker null clears sticker', () {
      notifier.setSticker('🎉');
      expect(notifier.state.sticker, '🎉');
      notifier.setSticker(null);
      expect(notifier.state.sticker, isNull);
    });

    test('setDeadline updates deadline', () {
      final deadline = DateTime(2025, 6, 15, 18, 0);
      notifier.setDeadline(deadline);
      expect(notifier.state.deadline, deadline);
    });

    test('setRecurringRule null clears rule', () {
      notifier.setRecurringRule('weekly');
      expect(notifier.state.recurringRule, 'weekly');
      notifier.setRecurringRule(null);
      expect(notifier.state.recurringRule, isNull);
    });

    test('reset restores initial state', () {
      notifier.setRecipient('user1', 'Alice');
      notifier.setContent('Test');
      notifier.setBackgroundColor('#FF0000');
      notifier.reset();
      expect(notifier.state.recipientId, isNull);
      expect(notifier.state.content, isNull);
      expect(notifier.state.backgroundColor, '#F9F506');
    });
  });
}
