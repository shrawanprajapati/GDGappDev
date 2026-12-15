import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_colors.dart';
import '../club_access.dart';
import '../club_live.dart';
import '../themes/club_theme_config.dart';

/// Project management is scoped to the selected club/council page.
///
/// Each page owns its project array. No shared GDG or demo cards are rendered
/// here, so a project posted by one club cannot appear on another club page.
class ClubProjectsTab extends StatelessWidget {
  const ClubProjectsTab({
    super.key,
    required this.client,
    required this.localRow,
    required this.id,
    required this.kind,
    required this.campus,
  });

  final SupabaseClient? client;
  final Map<String, dynamic>? localRow;
  final String id;
  final PageKind kind;
  final String campus;

  @override
  Widget build(BuildContext context) => ClubLive(
    client: client,
    localRow: localRow,
    id: id,
    kind: kind,
    campus: campus,
    tile: (data) => _ProjectsContent(
      data: data,
      client: client,
      localRow: localRow,
      id: id,
      kind: kind,
    ),
  );
}

class _ProjectsContent extends StatefulWidget {
  const _ProjectsContent({
    required this.data,
    required this.client,
    required this.localRow,
    required this.id,
    required this.kind,
  });

  final ClubPageData data;
  final SupabaseClient? client;
  final Map<String, dynamic>? localRow;
  final String id;
  final PageKind kind;

  @override
  State<_ProjectsContent> createState() => _ProjectsContentState();
}

class _ProjectsContentState extends State<_ProjectsContent> {
  late List<ClubProject> projects = List.of(widget.data.projects);
  late Future<bool> permission = _loadPermission();
  bool saving = false;

  Future<bool> _loadPermission() async {
    final client = widget.client;
    if (client == null) return true;
    return ClubAccess.isPageAdmin(
      client: client,
      kind: widget.kind,
      id: widget.id,
    );
  }

  @override
  void didUpdateWidget(_ProjectsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data.clubId != widget.data.clubId ||
        oldWidget.data.projects != widget.data.projects) {
      projects = List.of(widget.data.projects);
    }
    if (oldWidget.id != widget.id || oldWidget.kind != widget.kind) {
      permission = _loadPermission();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: permission,
    builder: (context, snapshot) {
      final canEdit = snapshot.data == true;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.data.clubName} projects',
                      style: const TextStyle(
                        color: ClubColors.textPrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Projects published by this page only',
                      style: TextStyle(
                        color: ClubColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (canEdit)
                FilledButton.icon(
                  onPressed: saving ? null : _openCreateProject,
                  icon: const Icon(Icons.add, size: 17),
                  label: const Text('New'),
                  style: FilledButton.styleFrom(
                    backgroundColor: ClubColors.primary,
                    foregroundColor: ClubColors.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (projects.isEmpty)
            _EmptyProjects(clubName: widget.data.clubName, canEdit: canEdit)
          else
            ...projects.map(_projectCard),
        ],
      );
    },
  );

  Widget _projectCard(ClubProject project) {
    final statusColor = switch (project.status.toLowerCase()) {
      'completed' => ClubColors.accent,
      'in progress' => ClubColors.primary,
      'closed' => ClubColors.textSecondary,
      _ => ClubColors.accent,
    };
    final schedule = [
      if (project.startDate.isNotEmpty) 'Starts ${project.startDate}',
      if (project.deadline.isNotEmpty) 'Deadline ${project.deadline}',
      if (project.timeline.isNotEmpty) project.timeline,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ClubColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: statusColor.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project.title,
                  style: const TextStyle(
                    color: ClubColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _StatusChip(label: project.status, color: statusColor),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            project.type,
            style: TextStyle(color: statusColor, fontSize: 12),
          ),
          if (project.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              project.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ClubColors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
          if (project.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final skill in project.skills)
                  Chip(
                    label: Text(skill),
                    labelStyle: const TextStyle(
                      color: ClubColors.textPrimary,
                      fontSize: 11,
                    ),
                    backgroundColor: ClubColors.background,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          if (schedule.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                for (final item in schedule)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule_outlined,
                        size: 15,
                        color: ClubColors.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item,
                        style: const TextStyle(
                          color: ClubColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.people_outline,
                size: 16,
                color: ClubColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                '${project.applicants} applications',
                style: const TextStyle(
                  color: ClubColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              if (project.applicants > 0)
                TextButton(
                  onPressed: () => _showApplicants(project),
                  child: const Text('View applicants'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateProject() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: ClubColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CreateProjectSheet(),
    );
    if (result == null || !mounted) return;

    final project = _projectFromMap(result);
    final next = [...projects, project];
    setState(() => saving = true);
    try {
      final client = widget.client;
      if (client != null) {
        await client
            .from(widget.kind.table)
            .update({
              'projects': [...next.map(_projectToMap)],
            })
            .eq('id', widget.id)
            .select('id')
            .single();
      } else {
        widget.localRow?['projects'] = [...next.map(_projectToMap)];
      }
      if (!mounted) return;
      setState(() => projects = next);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Project added to ${widget.data.clubName}.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save this project. Please retry.'),
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _showApplicants(ClubProject project) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ClubColors.surface,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Applicants · ${project.title}',
                style: const TextStyle(
                  color: ClubColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                project.applicants == 0
                    ? 'No applications found yet.'
                    : '${project.applicants} applications are linked to this project. Applicant profiles will appear here once student applications are enabled for club projects.',
                style: const TextStyle(
                  color: ClubColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects({required this.clubName, required this.canEdit});
  final String clubName;
  final bool canEdit;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: ClubColors.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.folder_open_outlined,
          color: ClubColors.accent,
          size: 42,
        ),
        const SizedBox(height: 12),
        Text(
          'No projects for $clubName',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ClubColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          canEdit
              ? 'Use New to publish the first project with its schedule and deadline.'
              : 'This club has not published a project yet.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: ClubColors.textSecondary),
        ),
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
    ),
  );
}

class _CreateProjectSheet extends StatefulWidget {
  const _CreateProjectSheet();

  @override
  State<_CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<_CreateProjectSheet> {
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final type = TextEditingController(text: 'Club project');
  final description = TextEditingController();
  final skills = TextEditingController();
  final budget = TextEditingController();
  final timeline = TextEditingController();
  DateTime? startDate;
  DateTime? deadline;
  String status = 'Open';

  @override
  void dispose() {
    title.dispose();
    type.dispose();
    description.dispose();
    skills.dispose();
    budget.dispose();
    timeline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Post a club project',
              style: TextStyle(
                color: ClubColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Students will see the schedule and deadline on this club page.',
              style: TextStyle(color: ClubColors.textSecondary),
            ),
            const SizedBox(height: 18),
            _field(title, 'Project title', requiredField: true),
            _field(type, 'Project type, e.g. Induction or Competition'),
            _field(description, 'Description', maxLines: 3),
            _field(skills, 'Required skills, comma separated'),
            Row(
              children: [
                Expanded(child: _dateField('Start date', startDate, true)),
                const SizedBox(width: 12),
                Expanded(child: _dateField('Deadline', deadline, false)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _field(budget, 'Budget / reward')),
                const SizedBox(width: 12),
                Expanded(child: _field(timeline, 'Timeline, e.g. 4 weeks')),
              ],
            ),
            DropdownButtonFormField<String>(
              initialValue: status,
              dropdownColor: ClubColors.surface,
              style: const TextStyle(color: ClubColors.textPrimary),
              decoration: _decoration('Status'),
              items: const [
                DropdownMenuItem(value: 'Open', child: Text('Open')),
                DropdownMenuItem(
                  value: 'In Progress',
                  child: Text('In Progress'),
                ),
                DropdownMenuItem(value: 'Closed', child: Text('Closed')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => status = value);
              },
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: ClubColors.primary,
                  foregroundColor: ClubColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Publish project'),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool requiredField = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: ClubColors.textPrimary),
      validator: requiredField
          ? (value) =>
                value == null || value.trim().isEmpty ? 'Enter $label' : null
          : null,
      decoration: _decoration(label),
    ),
  );

  Widget _dateField(String label, DateTime? value, bool isStart) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: () => _pickDate(isStart),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _decoration(label).copyWith(
          suffixIcon: const Icon(
            Icons.calendar_month_outlined,
            color: ClubColors.textSecondary,
          ),
        ),
        child: Text(
          value == null ? 'Select date' : _date(value),
          style: TextStyle(
            color: value == null
                ? ClubColors.textSecondary
                : ClubColors.textPrimary,
          ),
        ),
      ),
    ),
  );

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: ClubColors.textSecondary),
    filled: true,
    fillColor: ClubColors.background,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: ClubColors.accent),
    ),
  );

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDate: isStart ? startDate ?? now : deadline ?? now,
    );
    if (!mounted || picked == null) return;
    setState(() {
      if (isStart) {
        startDate = picked;
      } else {
        deadline = picked;
      }
    });
  }

  void _submit() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(context, {
      'id': 'club-project-${DateTime.now().microsecondsSinceEpoch}',
      'title': title.text.trim(),
      'type': type.text.trim().isEmpty ? 'Club project' : type.text.trim(),
      'description': description.text.trim(),
      'skills': [
        for (final skill in skills.text.split(','))
          if (skill.trim().isNotEmpty) skill.trim(),
      ],
      'budget': budget.text.trim(),
      'timeline': timeline.text.trim(),
      'start_date': startDate == null ? '' : _date(startDate!),
      'deadline': deadline == null ? '' : _date(deadline!),
      'status': status,
      'applicants': 0,
    });
  }
}

ClubProject _projectFromMap(Map<String, dynamic> map) => ClubProject(
  id: '${map['id']}',
  title: '${map['title'] ?? ''}',
  type: '${map['type'] ?? 'Club project'}',
  description: '${map['description'] ?? ''}',
  skills: [for (final skill in (map['skills'] as List? ?? const [])) '$skill'],
  budget: '${map['budget'] ?? ''}',
  timeline: '${map['timeline'] ?? ''}',
  startDate: '${map['start_date'] ?? ''}',
  deadline: '${map['deadline'] ?? ''}',
  status: '${map['status'] ?? 'Open'}',
  applicants: int.tryParse('${map['applicants'] ?? 0}') ?? 0,
);

Map<String, dynamic> _projectToMap(ClubProject project) => {
  'id': project.id,
  'title': project.title,
  'type': project.type,
  'description': project.description,
  'skills': project.skills,
  'budget': project.budget,
  'timeline': project.timeline,
  'start_date': project.startDate,
  'deadline': project.deadline,
  'status': project.status,
  'applicants': project.applicants,
};

String _date(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
