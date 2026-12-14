import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/onboarding/onboarding_page.dart';

void main() {
  testWidgets('Welcome adapts to window resizing and keeps actions reachable', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: OnboardingPage()));
    await tester.pump(const Duration(seconds: 1));
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(844, 390),
      Size(768, 1024),
      Size(920, 650),
      Size(1440, 800),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      final artwork = find.image(const AssetImage('assets/campus.webp'));
      expect(artwork, findsOneWidget);
      expect(find.textContaining('Discover student clubs'), findsOneWidget);
      final member = find.text('University member');
      if (size.width >= 920) {
        expect(
          tester.getRect(artwork).right,
          lessThan(tester.getRect(member).left),
        );
      } else {
        expect(
          tester.getRect(artwork).bottom,
          lessThan(tester.getRect(member).top),
        );
      }
      final button = find.byWidgetPredicate(
        (widget) => widget is ElevatedButton,
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.getSize(button).width, lessThanOrEqualTo(520));
      for (final label in ['Continue as guest', 'Business owner']) {
        final option = find.text(label);
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        expect(option.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
