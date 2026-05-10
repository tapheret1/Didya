import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/badges/data/badge_provider.dart';

void main() {
  group('BadgeProvider', () {
    test('module is importable', () {
      expect(badgeDisplayListProvider, isNotNull);
    });
  });
}
