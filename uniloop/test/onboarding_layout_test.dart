import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/onboarding/onboarding_page.dart';

void main() {
  testWidgets('Welcome adapts to window resizing and keeps actions reachable', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: OnboardingPage()));
    await tester.pump(const Duration(seconds: 1));
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(844, 390),
      Size(768, 1024),
      Size(1440, 800),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      final button = find.byWidgetPredicate(
        (widget) => widget is ElevatedButton,
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.getSize(button).width, lessThanOrEqualTo(520));
      expect(tester.takeException(), isNull);
    }
  });
}
