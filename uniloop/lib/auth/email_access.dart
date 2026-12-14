import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String get authCallback =>
    kIsWeb ? '${Uri.base.origin}/' : 'in.uniloop.app://login-callback/';

const _ink = Color(0xFF173C31);
const _muted = Color(0xFF58625C);

class EmailAccessButton extends StatelessWidget {
  const EmailAccessButton({
    super.key,
    required this.client,
    required this.enabled,
  });
  final SupabaseClient client;
  final bool enabled;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: enabled
        ? () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EmailAccessPage(client: client),
            ),
          )
        : null,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      backgroundColor: Colors.white,
      foregroundColor: _ink,
      side: const BorderSide(color: Color(0xFFB7C9C0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    icon: const Icon(Icons.mail_outline_rounded, size: 21),
    label: const Text(
      'Continue with email',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}

enum _Mode { login, signup, forgot, recovery }

class EmailAccessPage extends StatefulWidget {
  const EmailAccessPage({
    super.key,
    required this.client,
    this.recovery = false,
  });
  final SupabaseClient client;
  final bool recovery;

  @override
  State<EmailAccessPage> createState() => _EmailAccessPageState();
}

class _EmailAccessPageState extends State<EmailAccessPage> {
  late _Mode mode = widget.recovery ? _Mode.recovery : _Mode.login;
  var form = GlobalKey<FormState>();
  final email = TextEditingController();
  final name = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool hidden = true;
  String? error;
  String? notice;

  @override
  void dispose() {
    email.dispose();
    name.dispose();
    password.dispose();
    super.dispose();
  }

  void change(_Mode next, {String? message}) {
    FocusScope.of(context).unfocus();
    setState(() {
      form = GlobalKey<FormState>();
      password.clear();
      hidden = true;
      mode = next;
      error = null;
      notice = message;
    });
  }

  Future<void> submit({bool cancel = false}) async {
    if (busy || (!cancel && !form.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
      notice = null;
    });
    final auth = widget.client.auth;
    final address = email.text.trim();
    try {
      if (cancel) {
        await auth.signOut(scope: SignOutScope.local);
        return;
      }
      switch (mode) {
        case _Mode.login:
          await auth.signInWithPassword(
            email: address,
            password: password.text,
          );
        case _Mode.signup:
          final response = await auth.signUp(
            email: address,
            password: password.text,
            data: {'full_name': name.text.trim()},
            emailRedirectTo: authCallback,
          );
          if (mounted && response.session == null) {
            change(
              _Mode.login,
              message:
                  'Check your inbox for a confirmation link. Open it on this device in the same browser or app. Already have an account? Sign in or reset your password.',
            );
          }
        case _Mode.forgot:
          await auth.resetPasswordForEmail(address, redirectTo: authCallback);
          if (mounted) {
            change(
              _Mode.login,
              message:
                  'If this email has an account, open the reset link on this device in the same browser or app.',
            );
          }
        case _Mode.recovery:
          await auth.updateUser(UserAttributes(password: password.text));
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(
          () => error = switch (e.code) {
            'invalid_credentials' =>
              'Check your email and password. If you used Google before, try Forgot password.',
            'email_not_confirmed' =>
              'Confirm your email using the link in your inbox before signing in.',
            'weak_password' =>
              'Choose a stronger password with letters, numbers and symbols.',
            'same_password' => 'Choose a different password.',
            'over_email_send_rate_limit' || 'over_request_rate_limit' =>
              'Too many attempts. Wait a few minutes and try again.',
            'user_already_exists' ||
            'email_exists' => 'Try signing in or resetting your password.',
            _ =>
              'Could not complete your request. Check your details and try again.',
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              error = 'Could not connect. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final login = mode == _Mode.login;
    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _ink,
        ).copyWith(primary: _ink),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF5E6),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 450,
                    minHeight: bounds.maxHeight,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      if (!widget.recovery)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: busy
                                ? null
                                : () {
                                    if (login) {
                                      Navigator.pop(context);
                                    } else {
                                      change(_Mode.login);
                                    }
                                  },
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: Text(
                              login ? 'Back to UniLoop' : 'Back to sign in',
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: EdgeInsets.all(
                            bounds.maxWidth < 400 ? 18 : 30,
                          ),
                          child: _fields(),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fields() {
    final login = mode == _Mode.login;
    final signup = mode == _Mode.signup;
    final (title, subtitle, action) = switch (mode) {
      _Mode.login => (
        'Sign in with email',
        'Use your UniLoop password.',
        'Sign in',
      ),
      _Mode.signup => (
        'Create your account',
        'Use your university email for campus access. Choose a password just for UniLoop.',
        'Create account',
      ),
      _Mode.forgot => (
        'Reset your password',
        'Enter your email and we’ll send you a reset link.',
        'Send reset link',
      ),
      _Mode.recovery => (
        'Choose a new password',
        'Set a new password for your UniLoop account.',
        'Save password',
      ),
    };
    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.all_inclusive_rounded,
                size: 42,
                color: Color(0xFFB34725),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              notice ?? subtitle,

              style: const TextStyle(color: _muted, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 22),
            if (signup) ...[
              TextFormField(
                key: const ValueKey('name'),
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name'),
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    value!.trim().isEmpty || value.trim().length > 100
                    ? 'Enter your name (up to 100 characters).'
                    : null,
              ),
              const SizedBox(height: 16),
            ],
            if (!widget.recovery) ...[
              TextFormField(
                key: const ValueKey('email'),
                controller: email,
                decoration: const InputDecoration(labelText: 'Email address'),
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                textInputAction: mode == _Mode.forgot
                    ? TextInputAction.done
                    : TextInputAction.next,
                onFieldSubmitted: mode == _Mode.forgot ? (_) => submit() : null,
                validator: (value) =>
                    RegExp(
                      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                    ).hasMatch(value!.trim())
                    ? null
                    : 'Enter a valid email address.',
              ),
              const SizedBox(height: 16),
            ],
            if (mode != _Mode.forgot)
              TextFormField(
                key: const ValueKey('password'),
                controller: password,
                obscureText: hidden,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: [
                  login ? AutofillHints.password : AutofillHints.newPassword,
                ],
                decoration: InputDecoration(
                  labelText: login ? 'Password' : 'New password',
                  helperText: login ? null : 'At least 8 characters',
                  suffixIcon: IconButton(
                    tooltip: hidden ? 'Show password' : 'Hide password',
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => hidden = !hidden),
                  ),
                ),
                onFieldSubmitted: (_) => submit(),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Enter your password.';
                  }
                  if (!login && value.length < 8) {
                    return 'Use at least 8 characters.';
                  }
                  return null;
                },
              ),
            if (login)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy ? null : () => change(_Mode.forgot),
                  child: const Text('Forgot password?'),
                ),
              ),
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  error!,
                  style: const TextStyle(color: Color(0xFFAA331B)),
                ),
              ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: busy ? null : submit,
              child: Text(busy ? 'Please wait…' : action),
            ),
            if (login)
              TextButton(
                onPressed: busy ? null : () => change(_Mode.signup),
                child: const Text('Create account'),
              ),
            if (widget.recovery)
              TextButton(
                onPressed: busy ? null : () => submit(cancel: true),
                child: const Text('Cancel and sign out'),
              ),
          ],
        ),
      ),
    );
  }
}
