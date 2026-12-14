import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/auth/email_access.dart';
import 'package:uniloop/onboarding/onboarding_page.dart';

class _Client extends Fake implements SupabaseClient {
  @override
  final _Auth auth = _Auth();
}

class _Auth extends Fake implements GoTrueClient {
  String? login;
  String? signup;
  String? reset;
  bool updated = false;

  @override
  Future<AuthResponse> signInWithPassword({
    String? email,
    String? phone,
    required String password,
    String? captchaToken,
  }) async {
    login = email;
    throw const AuthException('failure', code: 'invalid_credentials');
  }

  @override
  Future<AuthResponse> signUp({
    String? email,
    String? phone,
    required String password,
    String? emailRedirectTo,
    Map<String, dynamic>? data,
    String? captchaToken,
    OtpChannel channel = OtpChannel.sms,
  }) async {
    expect(data?['full_name'], 'Ada');
    expect(emailRedirectTo, authCallback);
    signup = email;
    return AuthResponse();
  }

  @override
  Future<void> resetPasswordForEmail(
    String email, {
    String? redirectTo,
    String? captchaToken,
  }) async {
    expect(redirectTo, authCallback);
    reset = email;
  }

  @override
  Future<UserResponse> updateUser(
    UserAttributes attributes, {
    String? emailRedirectTo,
  }) async {
    updated = attributes.password == 'test-only-password';
    return UserResponse.fromJson({});
  }
}

void main() {
  testWidgets(
    'Email login, registration and reset requests from mobile onboarding',
    (tester) async {
      final client = _Client();
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(home: OnboardingPage(client: client)),
      );
      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      final password = find.byKey(const ValueKey('password'));
      const address = 'ada@example.com';
      await tap('Continue with email');
      await tap('Sign in');
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(client.auth.login, isNull);
      await tester.enterText(find.byKey(const ValueKey('email')), address);
      await tester.enterText(password, 'test-only-password');
      await tap('Sign in');
      expect(client.auth.login, address);
      expect(find.textContaining('Check your email'), findsOneWidget);
      await tap('Create account');
      await tester.enterText(find.byKey(const ValueKey('name')), 'Ada');
      await tester.enterText(password, 'short');
      await tap('Create account');
      expect(client.auth.signup, isNull);
      await tester.enterText(password, 'test-only-password');
      await tap('Create account');
      expect(client.auth.signup, address);
      expect(find.textContaining('Check your inbox'), findsOneWidget);
      await tap('Forgot password?');
      expect(password, findsNothing);
      await tap('Send reset link');
      expect(client.auth.reset, address);
      expect(find.textContaining('If this email'), findsOneWidget);
      await tap('Back to UniLoop');
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Recovery sets the new password using the existing session', (
    tester,
  ) async {
    final client = _Client();
    await tester.pumpWidget(
      MaterialApp(home: EmailAccessPage(client: client, recovery: true)),
    );
    await tester.enterText(find.byType(TextFormField), 'test-only-password');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();
    expect(client.auth.updated, isTrue);
  });
}
