import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uniloop/main.dart';
import 'package:uniloop/core/data/mock_store.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/onboarding/onboarding_page.dart';
import 'package:uniloop/core/app_routes.dart';
import 'package:uniloop/student/dashboard/student_dashboard.dart';
import 'package:uniloop/auth/campus_access.dart';

class _LoginClient extends Fake implements SupabaseClient {}

void main() {
  test(
    'IITI student format is restricted to known prefixes and exact domain',
    () {
      for (final prefix in ['ce', 'CSE', 'che', 'mc', 'ee']) {
        expect(looksLikeIitiStudent('${prefix}250001234@iiti.ac.in'), isTrue);
      }
      for (final email in [
        'ce250001234@gmail.com',
        'ce250001234@iiti.ac.in.test',
        'staff250001234@iiti.ac.in',
        'ce123@iiti.ac.in',
        'ce250001234+tag@iiti.ac.in',
      ]) {
        expect(looksLikeIitiStudent(email), isFalse);
      }
    },
  );

  testWidgets('Student session restores tabs, drawer and personal profile', (
    tester,
  ) async {
    MockStore.beginStudentSession('test-id', 'Ada Example', 'test@example.com');
    addTearDown(() => MockStore.endStudentSession('test-id'));
    await tester.pumpWidget(
      MaterialApp(
        home: StudentDashboard(displayName: 'Ada Example', signOut: () {}),
      ),
    );
    for (final tab in ['Home', 'Teams', 'Marketplace', 'Loop AI']) {
      expect(find.text(tab), findsOneWidget);
    }
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Ada Example'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ada Example'), findsOneWidget);
    expect(find.text('Shrawan Prajapati'), findsNothing);
  });
  testWidgets('Connected login has Google and no self-assigned roles', (
    tester,
  ) async {
    final client = _LoginClient();
    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingPage(client: client),
        routes: {
          AppRoutes.explore: (_) => const Scaffold(body: Text('Directory')),
          AppRoutes.industryLogin: (_) => const Scaffold(body: Text('Company')),
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('University member'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Select your role'), findsNothing);
    expect(find.text('Log In'), findsNothing);
    for (final entry in [
      ('Continue as guest', 'Directory'),
      ('Business owner', 'Company'),
    ]) {
      final option = find.text(entry.$1);
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(find.text(entry.$2), findsOneWidget);
      Navigator.pop(tester.element(find.text(entry.$2)));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Campus dashboard uses the real name and sign-out callback', (
    tester,
  ) async {
    var signedOut = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StudentDashboard(
          displayName: 'Ada Example',
          campus: const Text('student · pending'),
          signOut: () => signedOut = true,
        ),
      ),
    );
    expect(find.textContaining('Ada'), findsOneWidget);
    expect(find.text('student · pending'), findsOneWidget);
    expect(find.text('Teams'), findsNothing);
    await tester.tap(find.text('Sign out'));
    expect(signedOut, isTrue);
  });

  test('Only hosted Supabase URLs and publishable keys are accepted', () {
    const url = 'https://example.supabase.co';
    const key = 'sb_publishable_example';
    expect(validConfig(url, key), isTrue);
    expect(validConfig(url, 'sb_secret_example'), isFalse);
    expect(validConfig('http://example.supabase.co', key), isFalse);
    expect(validConfig('', ''), isFalse);
  });

  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const UniloopApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
