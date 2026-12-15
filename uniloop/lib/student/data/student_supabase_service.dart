import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/data/mock_store.dart';

/// The single data seam used by the student UI.
///
/// Supabase is preferred when an authenticated client is available. Demo mode
/// remains usable when the schema has not yet been applied by falling back to
/// the existing local store.
class StudentSupabaseService {
  StudentSupabaseService(this.client);
  final SupabaseClient? client;

  String? get userId =>
      client?.auth.currentUser?.id ?? MockStore.instance.currentUserId;
  bool get isLive => client != null && client!.auth.currentUser != null;

  Future<Map<String, dynamic>> profile() async {
    final fallback = Map<String, dynamic>.from(
      MockStore.instance.currentUser ?? {'name': 'Student'},
    );
    if (!isLive) return fallback;
    try {
      final row = await client!
          .from('profiles')
          .select(
            'id,display_name,bio,about,github,linkedin,skills,interests,clubs,achievements,projects,resume_reference',
          )
          .eq('id', userId!)
          .maybeSingle();
      if (row == null) return fallback;
      return {
        ...fallback,
        ...Map<String, dynamic>.from(row),
        'id': row['id'],
        'name': row['display_name'] ?? fallback['name'],
        'resumeName': row['resume_reference'] ?? fallback['resumeName'],
      };
    } catch (_) {
      return fallback;
    }
  }

  Future<List<Map<String, dynamic>>> projects() async {
    if (!isLive) return _fallbackProjects();
    try {
      final rows = await client!
          .from('student_projects')
          .select()
          .order('created_at', ascending: false);
      return [for (final row in rows) _project(Map<String, dynamic>.from(row))];
    } catch (_) {
      // Never show demo projects to an authenticated user. An empty result
      // keeps the UI honest and lets the page render its empty state.
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> events() async {
    if (!isLive) return _fallbackEvents();
    try {
      final rows = await client!
          .from('student_events')
          .select()
          .order('starts_at');
      return [for (final row in rows) _event(Map<String, dynamic>.from(row))];
    } catch (_) {
      return _fallbackEvents();
    }
  }

  Future<List<Map<String, dynamic>>> teams() async {
    if (!isLive) return _fallbackTeams();
    try {
      final rows = await client!
          .from('student_teams')
          .select()
          .order('created_at', ascending: false);
      return [for (final row in rows) _team(Map<String, dynamic>.from(row))];
    } catch (_) {
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> reminders() async {
    final fallback = [
      {
        'title': 'Submit workspace milestone',
        'detail': 'Campus Mobility Platform',
        'date': 'Today · 8:00 PM',
        'done': false,
        'kind': 'Project',
      },
      {
        'title': 'Complete GDG application form',
        'detail': 'Technical Club induction',
        'date': 'Tomorrow · 11:59 PM',
        'done': false,
        'kind': 'Form',
      },
    ];
    if (!isLive) return [...fallback, ...MockStore.instance.reminders];
    try {
      final rows = await client!
          .from('student_reminders')
          .select()
          .eq('user_id', userId!)
          .order('due_at');
      return [
        for (final row in rows)
          {
            ...Map<String, dynamic>.from(row),
            'date': _formatDate(row['due_at']),
            'done': row['is_done'] ?? false,
          },
      ];
    } catch (_) {
      // Live accounts must not fall back to seeded demo reminders.
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> notifications() async {
    if (!isLive) {
      return [
        for (final item in MockStore.instance.notifications.where(
          (item) => item['userId'] == userId,
        ))
          {
            ...Map<String, dynamic>.from(item),
            'is_read': item['is_read'] ?? item['read'] ?? false,
            'kind': item['kind'] ?? item['type'] ?? 'Campus',
            'text': item['text'] ?? item['desc'] ?? '',
          },
      ];
    }
    try {
      final rows = await client!
          .from('student_notifications')
          .select()
          .eq('user_id', userId!)
          .order('created_at', ascending: false);
      return [for (final row in rows) Map<String, dynamic>.from(row)];
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> opportunities({String? kind}) async {
    final fallback = _fallbackOpportunities();
    if (!isLive) {
      return kind == null
          ? fallback
          : fallback.where((item) => item['kind'] == kind).toList();
    }
    try {
      final rows = kind == null
          ? await client!
                .from('student_opportunities')
                .select()
                .order('created_at', ascending: false)
          : await client!
                .from('student_opportunities')
                .select()
                .eq('kind', kind)
                .order('created_at', ascending: false);
      return [
        for (final row in rows) _opportunity(Map<String, dynamic>.from(row)),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveProfile(Map<String, dynamic> changes) async {
    if (!isLive) {
      await MockStore.instance.updateCurrentUser(changes);
      return;
    }
    final mapped = <String, dynamic>{
      if (changes['name'] != null) 'display_name': changes['name'],
      for (final key in [
        'bio',
        'about',
        'github',
        'linkedin',
        'skills',
        'interests',
        'clubs',
        'achievements',
        'projects',
        'resume_reference',
      ])
        if (changes.containsKey(key)) key: changes[key],
    };
    if (mapped.isNotEmpty) {
      await client!.from('profiles').update(mapped).eq('id', userId!);
    }
  }

  Future<void> applyToProject({
    required String projectId,
    required String coverNote,
    String? teamId,
  }) async {
    if (!isLive) {
      MockStore.instance.addApplication({
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'projectId': projectId,
        'studentId': userId,
        'status': 'Applied',
        'coverNote': coverNote,
      });
      return;
    }
    await client!.from('student_project_applications').insert({
      'project_id': projectId,
      'student_id': userId,
      'team_id': teamId,
      'cover_note': coverNote,
    });
  }

  Future<void> registerForEvent(String eventId) async {
    if (!isLive) return;
    await client!.from('student_event_registrations').upsert({
      'event_id': eventId,
      'student_id': userId,
    });
  }

  Future<void> createTeam({
    required String id,
    required String name,
    required String projectName,
    required List<String> skills,
  }) async {
    if (!isLive) {
      MockStore.instance.teams.insert(0, {
        'id': id,
        'name': name,
        'project': projectName,
        'members': [userId],
        'skills': skills,
      });
      return;
    }
    await client!.from('student_teams').insert({
      'id': id,
      'name': name,
      'project_name': projectName,
      'skills': skills,
      'created_by': userId,
    });
    await client!.from('student_team_members').insert({
      'team_id': id,
      'user_id': userId,
      'membership_role': 'Leader',
    });
  }

  Future<void> inviteToTeam({
    required String teamId,
    required String email,
  }) async {
    if (!isLive) return;
    await client!.from('student_team_invites').insert({
      'team_id': teamId,
      'inviter_id': userId,
      'invitee_email': email,
    });
  }

  Future<void> addTask({
    required String title,
    required String priority,
    String? assignedTo,
    DateTime? dueDate,
    String? projectId,
    String? teamId,
  }) async {
    if (!isLive || teamId == null) {
      MockStore.instance.addTask({
        'title': title,
        'priority': priority,
        'assignedTo': assignedTo ?? 'You',
        'due': dueDate == null ? 'Unscheduled' : _formatDate(dueDate),
        'status': 'Pending',
      });
      return;
    }
    await client!.from('student_tasks').insert({
      'title': title,
      'priority': priority,
      'assigned_to': assignedTo,
      'due_date': dueDate?.toIso8601String().split('T').first,
      'project_id': projectId,
      'team_id': teamId,
      'created_by': userId,
    });
  }

  Future<void> submitMilestone({
    required String title,
    required String link,
    required String notes,
    String? projectId,
    String? teamId,
  }) async {
    if (!isLive || teamId == null || projectId == null) {
      MockStore.instance.addMilestone({
        'title': title,
        'status': 'Pending Review',
        'feedback': notes,
        'submissionLink': link,
      });
      return;
    }
    await client!.from('student_milestones').insert({
      'title': title,
      'submission_link': link,
      'submission_notes': notes,
      'project_id': projectId,
      'team_id': teamId,
      'submitted_by': userId,
    });
  }

  Future<void> reportIssue({
    required String title,
    required String detail,
    String? projectId,
  }) async {
    if (!isLive) {
      MockStore.instance.addReport({
        'title': title,
        'detail': detail,
        'projectId': projectId,
        'reporterId': userId,
      });
      return;
    }
    await client!.from('student_issue_reports').insert({
      'reporter_id': userId,
      'project_id': projectId,
      'title': title,
      'detail': detail,
    });
  }

  Future<void> addReminder({
    required String title,
    required String detail,
    String kind = 'Personal',
    DateTime? dueAt,
  }) async {
    if (!isLive) {
      MockStore.instance.addReminder({
        'title': title,
        'detail': detail,
        'date': 'Added just now',
        'done': false,
        'kind': kind,
      });
      return;
    }
    await client!.from('student_reminders').insert({
      'user_id': userId,
      'title': title,
      'detail': detail,
      'kind': kind,
      'due_at': dueAt?.toIso8601String(),
    });
  }

  Future<void> setReminderDone(String id, bool done) async {
    if (!isLive) return;
    await client!
        .from('student_reminders')
        .update({'is_done': done})
        .eq('id', id)
        .eq('user_id', userId!);
  }

  Future<void> markNotificationRead(String id) async {
    if (!isLive) return;
    await client!
        .from('student_notifications')
        .update({'is_read': true})
        .eq('id', id)
        .eq('user_id', userId!);
  }

  List<Map<String, dynamic>> _fallbackProjects() => [
    for (final item in MockStore.instance.projects) _project(item),
  ];

  List<Map<String, dynamic>> _fallbackTeams() => [
    for (final item in MockStore.instance.teams) _team(item),
  ];

  List<Map<String, dynamic>> _fallbackEvents() => const [];

  List<Map<String, dynamic>> _fallbackOpportunities() => [
    {
      'id': 'summer-internship',
      'kind': 'Internship',
      'title': 'Summer Software Internship',
      'organization': 'Acme Labs',
      'description':
          'Build products with a university-facing engineering team.',
      'apply_link': '',
      'deadline': null,
    },
    {
      'id': 'merit-scholarship',
      'kind': 'Scholarship',
      'title': 'Institute Merit Scholarship',
      'organization': 'IIT Indore',
      'description':
          'Support for students with strong academic and community impact.',
      'apply_link': '',
      'deadline': null,
    },
    {
      'id': 'alumni-talk-product',
      'kind': 'Alumni talk',
      'title': 'From Campus to Product',
      'organization': 'UniLoop Alumni Network',
      'description':
          'A practical conversation about early-career product building.',
      'apply_link': '',
      'deadline': null,
    },
    {
      'id': 'campus-companies',
      'kind': 'Company',
      'title': 'Campus hiring partners',
      'organization': 'UniLoop Career Network',
      'description':
          'Explore companies that build with and hire from campus talent.',
      'apply_link': '',
      'deadline': null,
    },
  ];

  Map<String, dynamic> _project(Map<String, dynamic> row) => {
    ...row,
    'id': row['id'] ?? row['title'] ?? 'project',
    'title': row['title'] ?? 'Untitled project',
    'desc': row['desc'] ?? row['description'] ?? '',
    'description': row['description'] ?? row['desc'] ?? '',
    'postedBy': row['postedBy'] ?? row['posted_by_name'] ?? 'Campus partner',
    'skills': List<String>.from(row['skills'] ?? const <String>[]),
    'budget': row['budget'] ?? row['budget_label'] ?? 'Opportunity',
    'duration': row['duration'] ?? row['timeline'] ?? 'Flexible timeline',
    'type':
        row['type'] ??
        (('${row['postedBy'] ?? row['posted_by_name'] ?? ''}').contains('GDG')
            ? 'Induction'
            : (('${row['postedBy'] ?? row['posted_by_name'] ?? ''}').contains(
                    'Dr.',
                  )
                  ? 'Professor'
                  : 'Industrial')),
    'status': row['status'] ?? 'Open',
  };

  Map<String, dynamic> _team(Map<String, dynamic> row) => {
    ...row,
    'id': row['id'] ?? row['name'] ?? 'team',
    'name': row['name'] ?? 'Student team',
    'skills': List<String>.from(row['skills'] ?? const <String>[]),
  };

  Map<String, dynamic> _event(Map<String, dynamic> row) {
    final starts = DateTime.tryParse('${row['starts_at'] ?? ''}');
    return {
      ...row,
      'id': row['id'] ?? row['title'] ?? 'event',
      'title': row['title'] ?? 'Campus event',
      'subtitle': row['description'] ?? '',
      'date': starts == null
          ? ''
          : '${starts.day}/${starts.month}/${starts.year}',
      'day': starts == null ? '--' : starts.day.toString().padLeft(2, '0'),
      'month': starts == null ? '' : _months[starts.month - 1],
      'time': starts == null ? '' : _time(starts),
      'location': row['venue'] ?? 'Campus',
      'category': row['category'] ?? 'Campus',
      'organizer': row['source_page_name'] ?? '',
      'isOngoing': false,
      'colorIndex': 0,
    };
  }

  Map<String, dynamic> _opportunity(Map<String, dynamic> row) => {
    ...row,
    'id': row['id'] ?? row['title'] ?? 'opportunity',
    'kind': row['kind'] ?? 'Opportunity',
    'title': row['title'] ?? 'Campus opportunity',
    'organization': row['organization'] ?? '',
    'description': row['description'] ?? '',
    'apply_link': row['apply_link'] ?? '',
  };

  String _formatDate(dynamic value) {
    final date = DateTime.tryParse('${value ?? ''}');
    if (date == null) return 'No due date';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];
}
