import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/providers/premium_provider.dart';

void main() {
  group('isAdminProvider', () {
    test('provider is importable', () {
      expect(isAdminProvider, isNotNull);
    });
  });

  group('isPremiumProvider', () {
    test('provider is importable', () {
      expect(isPremiumProvider, isNotNull);
    });
  });
}
