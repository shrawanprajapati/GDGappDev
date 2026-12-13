import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../student/dashboard/student_dashboard.dart';

Future<void> startGoogleLogin(SupabaseClient client) async {
  final opened = await client.auth.signInWithOAuth(
    OAuthProvider.google,
    redirectTo: kIsWeb
        ? '${Uri.base.origin}/'
        : 'in.uniloop.app://login-callback/',
  );
  if (!opened) throw StateError('Browser unavailable');
}

bool validConfig(String url, String key) =>
    RegExp(r'^https://[a-z0-9]+\.supabase\.co/?$').hasMatch(url) &&
    key.startsWith('sb_publishable_') &&
    key.length > 15;

class CampusAccess extends StatefulWidget {
  const CampusAccess({super.key, required this.client});
  final SupabaseClient client;

  @override
  State<CampusAccess> createState() => _CampusAccessState();
}

class _CampusAccessState extends State<CampusAccess> {
  bool busy = false;
  int revision = 0;
  late final changes = widget.client.auth.onAuthStateChange;

  Future<void> perform(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not complete this action. Please retry.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          revision++;
        });
      }
    }
  }

  late final profile = widget.client
      .from('profiles')
      .select('display_name')
      .eq('id', widget.client.auth.currentUser!.id)
      .single();

  @override
  Widget build(BuildContext context) {
    final client = widget.client;
    return StreamBuilder<AuthState>(
      stream: changes,
      builder: (context, snapshot) {
        final user = client.auth.currentUser;
        if (user != null) {
          return FutureBuilder(
            future: profile,
            builder: (context, result) => StudentDashboard(
              displayName:
                  result.data?['display_name'] as String? ??
                  user.email ??
                  'Member',
              signOut: () =>
                  perform(() => client.auth.signOut(scope: SignOutScope.local)),
              campus: _Directory(
                key: ValueKey('${user.id}:$revision'),
                client: client,
                user: user,
                busy: busy,
                perform: perform,
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('UniLoop')),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (snapshot.hasError)
                    const Text('Sign-in failed. Please try again.'),
                  if (busy) const LinearProgressIndicator(),
                  _Directory(
                    key: ValueKey(revision),
                    client: client,
                    user: user,
                    busy: busy,
                    perform: perform,
                  ),
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () => perform(() => startGoogleLogin(client)),
                    child: const Text('Continue with Google'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Directory extends StatefulWidget {
  const _Directory({
    super.key,
    required this.client,
    required this.user,
    required this.busy,
    required this.perform,
  });
  final SupabaseClient client;
  final User? user;
  final bool busy;
  final Future<void> Function(Future<void> Function()) perform;

  @override
  State<_Directory> createState() => _DirectoryState();
}

class _DirectoryState extends State<_Directory> {
  late final data = load();

  Future<({List<PostgrestMap> colleges, List<PostgrestMap> memberships})>
  load() async {
    final client = widget.client;
    final user = widget.user;
    final colleges = await client
        .from('colleges')
        .select('id,name')
        .order('name');
    final memberships = user == null
        ? <PostgrestMap>[]
        : await client
              .from('college_memberships')
              .select('college_id,role,status')
              .eq('user_id', user.id);
    return (colleges: colleges, memberships: memberships);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return FutureBuilder(
      future: data,
      builder: (context, snapshot) {
        final result = snapshot.data;
        if (result == null && !snapshot.hasError) {
          return const CircularProgressIndicator();
        }
        return Column(
          children: [
            Text(
              user == null ? 'Explore colleges' : 'Campus access',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (user != null) Text(user.email ?? 'Signed in'),
            if (result == null) const Text('Unable to load colleges.'),
            if (result != null)
              for (final college in result.colleges)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          college['name'] as String,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        for (final member in result.memberships)
                          if (member['college_id'] == college['id'])
                            Text("${member['role']} · ${member['status']}"),
                        if (user != null &&
                            !result.memberships.any(
                              (m) =>
                                  m['college_id'] == college['id'] &&
                                  m['role'] == 'student',
                            ))
                          OutlinedButton(
                            onPressed: widget.busy
                                ? null
                                : () => widget.perform(() async {
                                    await widget.client
                                        .from('college_memberships')
                                        .insert({
                                          'user_id': user.id,
                                          'college_id': college['id'],
                                        });
                                  }),
                            child: const Text('Request student access'),
                          ),
                      ],
                    ),
                  ),
                ),
            TextButton(
              onPressed: widget.busy ? null : () => widget.perform(() async {}),
              child: const Text('Refresh'),
            ),
          ],
        );
      },
    );
  }
}
