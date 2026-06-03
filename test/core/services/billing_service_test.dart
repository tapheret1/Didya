import 'package:flutter_test/flutter_test.dart';
import 'package:didya/core/services/billing_service.dart';

void main() {
  group('BillingStatus', () {
    test('has all expected values', () {
      expect(
        BillingStatus.values,
        containsAll([
          BillingStatus.idle,
          BillingStatus.purchasing,
          BillingStatus.success,
          BillingStatus.error,
        ]),
      );
    });

    test('has exactly 4 values', () {
      expect(BillingStatus.values.length, 4);
    });
  });

  group('Product ID constants', () {
    test('monthly product ID follows convention', () {
      expect(kPremiumMonthly, 'didya_premium_monthly');
    });

    test('yearly product ID follows convention', () {
      expect(kPremiumYearly, 'didya_premium_yearly');
    });
  });
}
