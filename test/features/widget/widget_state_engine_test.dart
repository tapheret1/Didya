import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/widget/domain/widget_state_engine.dart';
import 'package:didya/features/task/data/task_model.dart';
import 'package:didya/core/l10n/app_strings.dart';

void main() {
  group('WidgetStateEngine', () {
    final now = DateTime(2024, 6, 15, 12, 0); // Noon

    TaskModel createTask({
      String id = 'task1',
      TaskStatus status = TaskStatus.pending,
      DateTime? deadline,
      DateTime? scheduledAt,
      DateTime? buzzedAt,
      ProofModel? proof,
      String senderId = 'sender1',
      String senderName = 'Sender',
    }) {
      return TaskModel(
        id: id,
        senderId: senderId,
        senderName: senderName,
        recipientId: 'recipient1',
        recipientName: 'Recipient',
        content: 'Test task',
        createdAt: now.subtract(const Duration(hours: 1)),
        deadline: deadline,
        scheduledAt: scheduledAt,
        status: status,
        buzzedAt: buzzedAt,
        proof: proof,
      );
    }

    test('1. scheduledAt in future -> not visible (idle)', () {
      final tasks = [
        createTask(
          scheduledAt: now.add(const Duration(hours: 1)), // Future
          deadline: now.add(const Duration(hours: 5)),
        ),
      ];

      final payload = WidgetStateEngine.compute(tasks: tasks, now: now);

      expect(payload.state, DidyaWidgetState.idle);
      expect(payload.title, SG.allTasksDone);
    });

    test('2. scheduledAt in past -> visible (active)', () {
      final tasks = [
        createTask(
          scheduledAt: now.subtract(const Duration(hours: 1)), // Past
          deadline: now.add(const Duration(hours: 5)),
        ),
      ];

      final payload = WidgetStateEngine.compute(tasks: tasks, now: now);

      expect(payload.state, DidyaWidgetState.active);
      expect(payload.title, 'Test task');
    });

    test('3. urgent threshold - deadline within 2 hours', () {
      final tasks = [
        createTask(
          deadline: now.add(const Duration(hours: 1, minutes: 30)), // Within 2h
        ),
      ];

      final payload = WidgetStateEngine.compute(tasks: tasks, now: now);

      expect(payload.state, DidyaWidgetState.urgent);
      expect(payload.subtitle, SG.nearDeadline);
      expect(payload.accent, '#FF5252');
    });

    test('4. deadline beyond threshold -> active (not urgent)', () {
      final tasks = [
        createTask(
          deadline: now.add(const Duration(hours: 5)), // Beyond 2h
        ),
      ];

      final payload = WidgetStateEngine.compute(tasks: tasks, now: now);

      expect(payload.state, DidyaWidgetState.active);
      expect(payload.accent, '#F9F506');
    });

    test('5. buzz takeover - buzzed task takes priority over deadline', () {
      final tasks = [
        createTask(
          id: 'task1',
          deadline: now.add(const Duration(hours: 1)), // Urgent deadline
        ),
        createTask(
          id: 'task2',
          status: TaskStatus.buzzed,
          buzzedAt: now.subtract(const Duration(minutes: 5)),
          deadline: now.add(const Duration(hours: 10)), // Far deadline
          senderName: 'BuzzSender',
        ),
      ];

      final payload = WidgetStateEngine.compute(tasks: tasks, now: now);

      expect(payload.state, DidyaWidgetState.urgent);
      expect(payload.subtitle, SG.senderUrgentWait('BuzzSender'));
    });

    test('6. overdue task -> filtered out, returns idle', () {
      // Engine now skips tasks past deadline, so a single overdue task = idle
      final tasks = [
        createTask(
          deadline: now.subtract(const Duration(hours: 1)), // Past due
        ),
      ];

      final payload = WidgetStateEngine.compute(tasks: tasks, now: now);

      expect(payload.state, DidyaWidgetState.idle);
      expect(payload.title, SG.allTasksDone);
    });

    test('7. feedback state - unseen proof takes priority', () {
      final tasks = [
        createTask(
          id: 'task_active',
          deadline: now.add(const Duration(hours: 1)),
        ),
        createTask(
          id: 'task_done',
          status: TaskStatus.done,
          senderName: 'ProofSender',
          proof: ProofModel(
            photoUrl: 'https://example.com/proof.jpg',
            capturedAt: now.subtract(const Duration(minutes: 10)),
          ),
        ),
      ];

      final payload = WidgetStateEngine.compute(
        tasks: tasks,
        now: now,
        seenProofIds: {}, // Empty = not seen
      );

      expect(payload.state, DidyaWidgetState.feedback);
      expect(payload.title, 'ProofSender');
      expect(payload.proofThumb, 'https://example.com/proof.jpg');
      expect(payload.accent, '#4CAF50');
    });

    test('8. seen proof -> ignored (falls back to active)', () {
      final tasks = [
        createTask(
          id: 'task_active',
          deadline: now.add(const Duration(hours: 5)),
        ),
        createTask(
          id: 'task_done',
          status: TaskStatus.done,
          proof: ProofModel(
            photoUrl: 'https://example.com/proof.jpg',
            capturedAt: now.subtract(const Duration(minutes: 10)),
          ),
        ),
      ];

      final payload = WidgetStateEngine.compute(
        tasks: tasks,
        now: now,
        seenProofIds: {'task_done'}, // Already seen
      );

      expect(payload.state, DidyaWidgetState.active);
    });

    test('9. no tasks -> idle state', () {
      final payload = WidgetStateEngine.compute(tasks: [], now: now);

      expect(payload.state, DidyaWidgetState.idle);
      expect(payload.title, SG.allTasksDone);
      expect(payload.subtitle, SG.youAreAwesome);
    });

    test('10. payload toJson produces valid output', () {
      final payload = WidgetPayload(
        state: DidyaWidgetState.urgent,
        title: 'Test Title',
        subtitle: 'Test Subtitle',
        deadline: DateTime(2024, 6, 15, 14, 0),
        accent: '#FF5252',
      );

      final json = payload.toJson();

      expect(json['state'], 'urgent');
      expect(json['title'], 'Test Title');
      expect(json['subtitle'], 'Test Subtitle');
      expect(json['deadline'], '2024-06-15T14:00:00.000');
      expect(json['accent'], '#FF5252');
      expect(json['taskCount'], 0);
      expect(json.containsKey('proofThumb'), false); // null excluded
    });
  });
}
