import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../events/student_events_page.dart';
import '../data/student_supabase_service.dart';
import '../projects/find_project_page.dart';
import '../projects/project_details_page.dart';
import '../student_ui.dart';
import '../../core/data/mock_store.dart';

class StudentHomeTab extends StatefulWidget {
  const StudentHomeTab({super.key, this.displayName, this.campus});
  final String? displayName;
  final Widget? campus;

  @override
  State<StudentHomeTab> createState() => _StudentHomeTabState();
}

class _StudentHomeTabState extends State<StudentHomeTab> {
  Future<List<Map<String, dynamic>>>? _projectsFuture;
  SupabaseClient? _loadedClient;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final student = MockStore.instance.currentUser;
    final scope = StudentSessionScope.maybeOf(context);
    final client = scope?.client ?? student?['campusClient'];
    if (_loadedClient != client) {
      _loadedClient = client;
      _projectsFuture = client == null
          ? Future<List<Map<String, dynamic>>>.value(const [])
          : StudentSupabaseService(client).projects();
    }
  }

  // 👈 1. Time ke hisaab se Greeting nikalne ka function
  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = MockStore.instance.currentUser;
    final scope = StudentSessionScope.maybeOf(context);
    final client = scope?.client ?? student?['campusClient'];
    final collegeId = student?['collegeId']?.toString();
    final studentName = (widget.displayName ?? student?['name'] ?? 'Student')
        .toString()
        .split(RegExp(r'\s+'))
        .first;
    final liveProjects =
        _projectsFuture ??
        (client == null
            ? Future<List<Map<String, dynamic>>>.value(const [])
            : StudentSupabaseService(client).projects());

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
      children: [
        Text(
          '${_getGreeting()}, $studentName 👋',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Make something meaningful on campus today.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 22),
        StudentHeroCard(
          eyebrow: 'YOUR CAMPUS LOOP',
          title: 'Find your next build.',
          subtitle:
              'Discover projects, teams and people who make campus exciting.',
          image: 'assets/student/student_home_hero.png',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FindProjectPage()),
          ),
        ),
        if (widget.campus != null) ...[
          const SizedBox(height: 16),
          StudentSurfaceCard(child: widget.campus!),
        ],
        const SizedBox(height: 28),
        const StudentSectionTitle('Events around you'),
        const SizedBox(height: 12),
        if (client != null && collegeId != null)
          HomeEvents(
            key: ValueKey((client, collegeId)),
            client: client,
            collegeId: collegeId,
          )
        else
          const StudentEmptyState(
            title: 'No live campus events are available for this account yet.',
            icon: Icons.event_busy_outlined,
          ),
        const SizedBox(height: 28),
        StudentSectionTitle(
          'Projects picked for you',
          action: 'Explore',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FindProjectPage()),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: liveProjects,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final projects = snapshot.data ?? const [];
            if (projects.isEmpty) {
              return const StudentEmptyState(
                title: 'No projects have been posted for you yet.',
                icon: Icons.work_off_outlined,
              );
            }
            return Column(
              children: [
                for (final project in projects.take(3))
                  _projectCard(context, project),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _projectCard(
    BuildContext context,
    Map<String, dynamic> project,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: StudentSurfaceCard(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProjectDetailsPage(projectData: project),
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.rocket_launch_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project['title']?.toString() ?? 'Campus project',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    project['postedBy']?.toString() ?? 'Campus community',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final skill
                          in (project['skills'] as List? ?? const []).take(3))
                        StudentTag(skill.toString()),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    ),
  );
}
