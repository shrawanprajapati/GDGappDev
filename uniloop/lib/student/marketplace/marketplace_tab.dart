import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../alumni/alumni_list_page.dart';
import '../data/student_supabase_service.dart';
import '../projects/find_project_page.dart';
import '../student_ui.dart';
import '../teams/student_teams_tab.dart';

class MarketplaceTab extends StatefulWidget {
  const MarketplaceTab({super.key});

  @override
  State<MarketplaceTab> createState() => _MarketplaceTabState();
}

class _MarketplaceTabState extends State<MarketplaceTab> {
  late StudentSupabaseService service;
  List<Map<String, dynamic>> projects = const [];
  bool loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    service = StudentSupabaseService(
      StudentSessionScope.maybeOf(context)?.client,
    );
    _load();
  }

  Future<void> _load() async {
    final value = await service.projects();
    if (mounted) setState(() => projects = value);
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: AppColors.accent,
    backgroundColor: AppColors.surface,
    onRefresh: _load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      children: [
        StudentHeroCard(
          eyebrow: 'STUDENT MARKETPLACE',
          title: 'Ideas become real here.',
          subtitle:
              'Find projects, collaborators and opportunities that fit your skills.',
          image: 'assets/student/student_marketplace_hero.png',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FindProjectPage()),
          ),
          icon: Icons.explore_rounded,
        ),
        const SizedBox(height: 24),
        StudentSectionTitle('Explore by goal'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _category(
                'Projects',
                Icons.rocket_launch_outlined,
                AppColors.primary,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FindProjectPage()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _category(
                'Teams',
                Icons.groups_2_outlined,
                AppColors.accent,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => StudentTeamsTab()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _category(
                'Mentors',
                Icons.school_outlined,
                AppColors.primary,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AlumniListPage()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        StudentSectionTitle(
          'Live project feed',
          action: '${projects.length} available',
        ),
        const SizedBox(height: 12),
        if (projects.isEmpty)
          const StudentEmptyState(
            title:
                'Projects will appear here when campus partners publish them.',
            icon: Icons.inventory_2_outlined,
          )
        else
          ...projects.take(4).map(_projectTile),
      ],
    ),
  );

  Widget _category(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: StudentSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 9),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _projectTile(Map<String, dynamic> project) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: StudentSurfaceCard(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FindProjectPage()),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                image: const DecorationImage(
                  image: AssetImage(
                    'assets/student/student_marketplace_hero.png',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
              child: Icon(
                Icons.work_outline_rounded,
                color: AppColors.textPrimary,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          project['title']?.toString() ?? 'Project',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StudentTag(
                        project['status']?.toString() ?? 'Open',
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    project['postedBy']?.toString() ?? 'Campus partner',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${project['budget']} · ${project['duration']}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
