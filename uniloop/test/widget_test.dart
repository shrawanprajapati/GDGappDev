import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uniloop/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/auth/university_login_page.dart';
import 'package:uniloop/student/dashboard/student_dashboard.dart';
import 'package:uniloop/auth/campus_access.dart';

class _LoginClient extends Fake implements SupabaseClient {}

void main() {
  testWidgets('Connected login has Google and no self-assigned roles', (
    tester,
  ) async {
    final client = _LoginClient();
    await tester.pumpWidget(
      MaterialApp(home: UniversityLoginPage(client: client)),
    );
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Select your role'), findsNothing);
    expect(find.text('Log In'), findsNothing);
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
