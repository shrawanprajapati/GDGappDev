import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../data/student_supabase_service.dart';
import '../student_ui.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  late StudentSupabaseService service;
  List<Map<String, dynamic>> reminders = const [];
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
    final result = await service.reminders();
    if (mounted) setState(() => reminders = result);
  }

  @override
  Widget build(BuildContext context) => StudentPageScaffold(
    title: 'My reminders',
    subtitle: 'Deadlines, forms and campus commitments',
    body: RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          StudentHeroCard(
            eyebrow: 'STAY IN THE LOOP',
            title: 'Small steps, big progress.',
            subtitle: 'Keep project deadlines and forms close at hand.',
            image: 'assets/student/student_opportunities_hero.png',
            icon: Icons.alarm_on_rounded,
          ),
          const SizedBox(height: 22),
          if (reminders.isEmpty)
            const SizedBox(
              height: 250,
              child: StudentEmptyState(
                title: 'No reminders yet. Add your first deadline.',
                icon: Icons.notifications_none_rounded,
              ),
            )
          else
            ...reminders.map(_tile),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textPrimary,
      onPressed: _addReminder,
      icon: const Icon(Icons.add_alarm_rounded),
      label: const Text('Add reminder'),
    ),
  );

  Widget _tile(Map<String, dynamic> reminder) {
    final done = reminder['done'] == true || reminder['is_done'] == true;
    final kind = reminder['kind']?.toString() ?? 'Personal';
    final color = kind == 'Form' ? AppColors.accent : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: StudentSurfaceCard(
        child: InkWell(
          onTap: () async {
            setState(() => reminder['done'] = !done);
            final id = reminder['id'];
            if (id != null) {
              try {
                await service.setReminderDone(id.toString(), !done);
              } catch (_) {
                if (mounted) setState(() => reminder['done'] = done);
              }
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  kind == 'Form'
                      ? Icons.assignment_outlined
                      : Icons.event_note_outlined,
                  color: color,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder['title']?.toString() ?? 'Reminder',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${reminder['detail'] ?? ''}\n${reminder['date'] ?? 'No due date'}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: done ? AppColors.accent : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addReminder() {
    final title = TextEditingController();
    final detail = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          22,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a reminder',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Keep the next important thing visible.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            _field(title, 'What should you remember?'),
            _field(detail, 'Details or deadline'),
            const SizedBox(height: 8),
            StudentGradientButton(
              label: 'Save reminder',
              icon: Icons.check_rounded,
              onPressed: () async {
                if (title.text.trim().isEmpty) return;
                await service.addReminder(
                  title: title.text.trim(),
                  detail: detail.text.trim().isEmpty
                      ? 'Personal reminder'
                      : detail.text.trim(),
                );
                if (!mounted || !sheetContext.mounted) return;
                Navigator.pop(sheetContext);
                await _load();
              },
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      title.dispose();
      detail.dispose();
    });
  }

  Widget _field(TextEditingController controller, String hint) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      style: TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textSecondary),
      ),
    ),
  );
}
