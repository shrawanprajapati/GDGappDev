import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../data/student_supabase_service.dart';
import '../student_ui.dart';
import 'project_details_page.dart';

class ProjectListPage extends StatefulWidget {
  const ProjectListPage({super.key, required this.category});
  final String category;

  @override
  State<ProjectListPage> createState() => _ProjectListPageState();
}

class _ProjectListPageState extends State<ProjectListPage> {
  late StudentSupabaseService service;
  List<Map<String, dynamic>> projects = const [];
  bool loaded = false;
  bool loading = false;
  int _requestId = 0;
  String query = '';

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
    final requestId = ++_requestId;
    if (mounted) setState(() => loading = true);
    try {
      final all = await service.projects();
      final filtered = all.where((item) {
        final matchesCategory = item['type'] == widget.category;
        final text = '${item['title']} ${item['postedBy']} ${item['skills']}'
            .toLowerCase();
        return matchesCategory && text.contains(query.toLowerCase());
      }).toList();
      if (mounted && requestId == _requestId) {
        setState(() => projects = filtered);
      }
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      title: Text(
        widget.category,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),
    body: RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          StudentHeroCard(
            eyebrow: widget.category.toUpperCase(),
            title: 'Build something that matters.',
            subtitle: 'Explore live opportunities from campus partners.',
            image: 'assets/student/student_marketplace_hero.png',
          ),
          const SizedBox(height: 18),
          TextField(
            onChanged: (value) {
              query = value;
              _load();
            },
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search by project, skill or organization',
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
              suffixIcon: Icon(Icons.tune_rounded, color: AppColors.accent),
            ),
          ),
          const SizedBox(height: 18),
          if (loading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 16),
          ],
          if (projects.isEmpty)
            const SizedBox(
              height: 260,
              child: StudentEmptyState(
                title: 'No projects found for this category.',
                icon: Icons.search_off_rounded,
              ),
            )
          else
            ...projects.map(_projectCard),
        ],
      ),
    ),
  );

  Widget _projectCard(Map<String, dynamic> project) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: StudentSurfaceCard(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProjectDetailsPage(projectData: project),
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project['title']?.toString() ?? 'Project',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StudentTag(
                  project['status']?.toString() ?? 'Open',
                  color: _statusColor(project['status']?.toString()),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              project['postedBy']?.toString() ?? 'Campus partner',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text(
              project['desc']?.toString() ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textSecondary, height: 1.35),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final skill in List<String>.from(
                  project['skills'] ?? const <String>[],
                ))
                  StudentTag(skill),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 16,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 6),
                Text(
                  '${project['budget']} · ${project['duration']}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.accent,
                  size: 19,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Color _statusColor(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'open':
        return AppColors.accent;
      case 'reviewing':
        return AppColors.primary;
      case 'closed':
        return AppColors.textSecondary;
      case 'in progress':
        return const Color(0xFF9A7BDE);
      default:
        return AppColors.textSecondary;
    }
  }
}
