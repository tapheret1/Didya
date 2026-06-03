import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/services/anniversary_service.dart';

void main() {
  group('Anniversary', () {
    test('constructor assigns fields', () {
      const ann = Anniversary(label: 'Birthday', month: 6, day: 15);
      expect(ann.label, 'Birthday');
      expect(ann.month, 6);
      expect(ann.day, 15);
    });

    test('fromMap parses correctly', () {
      final ann = Anniversary.fromMap({
        'label': 'Wedding',
        'month': 12,
        'day': 25,
      });
      expect(ann.label, 'Wedding');
      expect(ann.month, 12);
      expect(ann.day, 25);
    });

    test('fromMap uses defaults for missing fields', () {
      final ann = Anniversary.fromMap({});
      expect(ann.label, '');
      expect(ann.month, 1);
      expect(ann.day, 1);
    });

    test('toMap produces correct output', () {
      const ann = Anniversary(label: 'Test', month: 3, day: 14);
      final map = ann.toMap();
      expect(map['label'], 'Test');
      expect(map['month'], 3);
      expect(map['day'], 14);
    });

    test('roundtrip fromMap ↔ toMap preserves data', () {
      const original = Anniversary(label: 'Valentines', month: 2, day: 14);
      final restored = Anniversary.fromMap(original.toMap());
      expect(restored.label, original.label);
      expect(restored.month, original.month);
      expect(restored.day, original.day);
    });

    test('displayDate formats correctly with padding', () {
      const ann = Anniversary(label: 'Test', month: 3, day: 5);
      expect(ann.displayDate, '05/03');

      const ann2 = Anniversary(label: 'Test', month: 12, day: 25);
      expect(ann2.displayDate, '25/12');
    });
  });

  group('AnniversaryService', () {
    test('maxFreeAnniversaries is 3', () {
      expect(AnniversaryService.maxFreeAnniversaries, 3);
    });
  });
}
