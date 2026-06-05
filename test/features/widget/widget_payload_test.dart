import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/widget/domain/widget_state_engine.dart';

void main() {
  group('DidyaWidgetState', () {
    test('has all expected values', () {
      expect(
        DidyaWidgetState.values,
        containsAll([
          DidyaWidgetState.feedback,
          DidyaWidgetState.urgent,
          DidyaWidgetState.active,
          DidyaWidgetState.idle,
        ]),
      );
    });
  });

  group('WidgetPayload', () {
    test('constructor assigns fields', () {
      final deadline = DateTime(2025, 6, 15, 18, 0);
      final payload = WidgetPayload(
        state: DidyaWidgetState.active,
        title: 'Take medicine',
        subtitle: 'From Alice',
        deadline: deadline,
        accent: '#F9F506',
        taskCount: 3,
      );
      expect(payload.state, DidyaWidgetState.active);
      expect(payload.title, 'Take medicine');
      expect(payload.subtitle, 'From Alice');
      expect(payload.deadline, deadline);
      expect(payload.accent, '#F9F506');
      expect(payload.taskCount, 3);
    });

    test('toJson includes state name', () {
      final payload = WidgetPayload(
        state: DidyaWidgetState.urgent,
        title: 'Test',
        taskCount: 1,
      );
      final json = payload.toJson();
      expect(json['state'], 'urgent');
      expect(json['title'], 'Test');
      expect(json['taskCount'], 1);
    });

    test('toJson omits null fields', () {
      final payload = WidgetPayload(state: DidyaWidgetState.idle);
      final json = payload.toJson();
      expect(json.containsKey('state'), isTrue);
      expect(json.containsKey('taskCount'), isTrue);
      expect(json.containsKey('subtitle'), isFalse);
      expect(json.containsKey('deadline'), isFalse);
      expect(json.containsKey('accent'), isFalse);
    });

    test('toJson serializes deadline as ISO8601', () {
      final deadline = DateTime(2025, 6, 15, 18, 0);
      final payload = WidgetPayload(
        state: DidyaWidgetState.active,
        deadline: deadline,
      );
      final json = payload.toJson();
      expect(json['deadline'], deadline.toIso8601String());
    });

    test('toString contains state information', () {
      final payload = WidgetPayload(state: DidyaWidgetState.idle);
      expect(payload.toString(), contains('idle'));
    });
  });

  group('WidgetStateEngine', () {
    test('urgentThreshold is 2 hours', () {
      expect(WidgetStateEngine.urgentThreshold, const Duration(hours: 2));
    });
  });
}
