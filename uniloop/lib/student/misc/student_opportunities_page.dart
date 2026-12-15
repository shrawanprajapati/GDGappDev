import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../data/student_supabase_service.dart';
import '../student_ui.dart';

class StudentOpportunitiesPage extends StatefulWidget {
  const StudentOpportunitiesPage({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.heroTitle,
    required this.heroIcon,
  });

  final String kind;
  final String title;
  final String subtitle;
  final String heroTitle;
  final IconData heroIcon;

  @override
  State<StudentOpportunitiesPage> createState() =>
      _StudentOpportunitiesPageState();
}

class _StudentOpportunitiesPageState extends State<StudentOpportunitiesPage> {
  late StudentSupabaseService _service;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _service = StudentSupabaseService(
      StudentSessionScope.maybeOf(context)?.client,
    );
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _service.opportunities(kind: widget.kind);
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _takeAction(Map<String, dynamic> item) async {
    final link = item['apply_link']?.toString() ?? '';
    if (link.isNotEmpty) {
      final opened = await launchUrl(Uri.parse(link));
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open the application link.')),
        );
      }
      return;
    }
    await _service.addReminder(
      title: item['title']?.toString() ?? 'Opportunity follow-up',
      detail: item['organization']?.toString() ?? widget.title,
      kind: widget.kind == 'Scholarship' ? 'Form' : 'Personal',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved ${item['title']} to your reminders.')),
    );
  }

  @override
  Widget build(BuildContext context) => StudentPageScaffold(
    title: widget.title,
    subtitle: widget.subtitle,
    body: RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          StudentHeroCard(
            eyebrow: 'STUDENT DISCOVERY',
            title: widget.heroTitle,
            subtitle:
                'Keep the opportunities that feel right for your next step close by.',
            image: 'assets/student/student_opportunities_hero.png',
            icon: widget.heroIcon,
          ),
          const SizedBox(height: 24),
          if (_loading && _items.isEmpty)
            const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_items.isEmpty)
            StudentEmptyState(
              title: 'No ${widget.title.toLowerCase()} are published yet.',
              icon: widget.heroIcon,
            )
          else
            ..._items.map(_card),
        ],
      ),
    ),
  );

  Widget _card(Map<String, dynamic> item) {
    final actionLabel = widget.kind == 'Alumni talk'
        ? 'Save'
        : 'Save for later';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: StudentSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(widget.heroIcon, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title']?.toString() ?? 'Opportunity',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['organization']?.toString() ?? '',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                StudentTag(widget.kind, color: AppColors.accent),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              item['description']?.toString() ?? '',
              style: TextStyle(color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _takeAction(item),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: Text(actionLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
