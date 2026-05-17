import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/home/presentation/widgets/inbox_cards.dart';

void main() {
  group('InboxCards', () {
    test('HeroCard is importable', () {
      expect(HeroCard, isNotNull);
    });

    test('CompactCard is importable', () {
      expect(CompactCard, isNotNull);
    });

    test('ExpiredInboxCard is importable', () {
      expect(ExpiredInboxCard, isNotNull);
    });
  });
}
