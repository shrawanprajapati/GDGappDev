import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../student/dashboard/student_dashboard.dart';
import '../club/dashboard/club_dashboard.dart';
import '../core/data/mock_store.dart';
import '../core/data/student_profile.dart';
import '../core/data/student_files.dart';
import 'email_access.dart';

Future<void> startGoogleLogin(SupabaseClient client) async {
  final opened = await client.auth.signInWithOAuth(
    OAuthProvider.google,
    redirectTo: kIsWeb ? null : authCallback,
    authScreenLaunchMode: LaunchMode.externalApplication,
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

  String? activeId;
  late Future<({String name, bool student, bool clubAdmin})> profile =
      loadAccount();

  Future<({String name, bool student, bool clubAdmin})> loadAccount() async {
    final user = widget.client.auth.currentUser!;
    final access = await widget.client.rpc('my_student_access');
    final details = campusDetails(access as List, 'iiti');
    final adminMembership = await widget.client
        .from('college_memberships')
        .select('college_id')
        .eq('user_id', user.id)
        .eq('role', 'admin')
        .eq('status', 'verified')
        .limit(1)
        .maybeSingle();
    final clubAdmin = adminMembership != null;
    if (details == null) {
      if (activeId != null) MockStore.endStudentSession(activeId!);
      activeId = null;
      return (name: '', student: false, clubAdmin: clubAdmin);
    }
    final row = await widget.client
        .from('profiles')
        .select(profileColumns.values.join(','))
        .eq('id', user.id)
        .single();
    final name = row['display_name'] as String;
    if (mounted && widget.client.auth.currentUser?.id == user.id) {
      activeId = user.id;
      final client = widget.client;
      MockStore.beginStudentSession(
        user.id,
        name,
        user.email ?? '',
        details: {
          'campusClient': client,
          'files': StudentFiles(client, user),
          for (final field in profileColumns.entries)
            field.key: row[field.value],
          ...details,
        },
        persist: (edits) async {
          if (client.auth.currentUser?.id != user.id) {
            throw StateError('Session changed');
          }
          await client
              .from('profiles')
              .update(profileChanges(edits))
              .eq('id', user.id)
              .select('id')
              .single();
        },
      );
    }
    return (name: name, student: true, clubAdmin: clubAdmin);
  }

  @override
  void dispose() {
    if (activeId != null) MockStore.endStudentSession(activeId!);
    super.dispose();
  }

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
            builder: (context, result) {
              if (result.hasError) {
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Unable to load your campus profile.'),
                        TextButton(
                          onPressed: () =>
                              setState(() => profile = loadAccount()),
                          child: const Text('Retry'),
                        ),
                        TextButton(
                          onPressed: () => perform(
                            () =>
                                client.auth.signOut(scope: SignOutScope.local),
                          ),
                          child: const Text('Sign out'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!result.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (result.data!.clubAdmin) {
                return ClubDashboard(client: client);
              }
              if (result.data!.student) {
                return StudentDashboard(
                  client: client,
                  displayName: result.data!.name,
                  signOut: () => perform(
                    () => client.auth.signOut(scope: SignOutScope.local),
                  ),
                );
              }
              return Scaffold(
                appBar: AppBar(
                  title: const Text('UniLoop'),
                  actions: [
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => perform(
                              () => client.auth.signOut(
                                scope: SignOutScope.local,
                              ),
                            ),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: _Directory(
                        key: ValueKey('${user.id}:$revision'),
                        client: client,
                        user: user,
                        busy: busy,
                        perform: (action) async {
                          await perform(action);
                          if (mounted &&
                              client.auth.currentUser?.id == user.id) {
                            setState(() => profile = loadAccount());
                          }
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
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
                  EmailAccessButton(client: client, enabled: !busy),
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
    final memberships = user == null
        ? <PostgrestMap>[]
        : await client
              .from('college_memberships')
              .select('college_id,role,status')
              .eq('user_id', user.id);
    final query = client.from('colleges').select('id,name');
    final ids = memberships.map((row) => row['college_id'] as String).toSet();
    final colleges =
        await (ids.isEmpty ? query : query.inFilter('id', ids.toList())).order(
          'name',
        );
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
            if (user != null) ...[
              Text(user.email ?? 'Signed in'),
              const SizedBox(height: 12),
              const Text(
                'Student access requires a confirmed campus email that matches a student ID or approval from your college.',
                textAlign: TextAlign.center,
              ),
            ],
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
                              (m) => m['college_id'] == college['id'],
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
