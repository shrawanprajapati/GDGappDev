import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../data/student_supabase_service.dart';
import '../student_ui.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late StudentSupabaseService _service;
  List<Map<String, dynamic>> _notifications = const [];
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
    final notifications = await _service.notifications();
    if (!mounted) return;
    setState(() {
      _notifications = notifications;
      _loading = false;
    });
  }

  Future<void> _markAllRead() async {
    for (final item in _notifications) {
      final id = item['id']?.toString();
      if (id != null && id.isNotEmpty) {
        await _service.markNotificationRead(id);
      }
      item['is_read'] = true;
      item['read'] = true;
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read.')),
    );
  }

  Future<void> _markRead(Map<String, dynamic> notification) async {
    final id = notification['id']?.toString();
    if (id != null && id.isNotEmpty) {
      await _service.markNotificationRead(id);
    }
    if (!mounted) return;
    setState(() {
      notification['is_read'] = true;
      notification['read'] = true;
    });
  }

  @override
  Widget build(BuildContext context) => StudentPageScaffold(
    title: 'Notifications',
    subtitle: 'Stay close to your campus loop',
    actions: [
      IconButton(
        tooltip: 'Mark all read',
        onPressed: _notifications.isEmpty ? null : _markAllRead,
        icon: const Icon(Icons.done_all_rounded),
      ),
    ],
    body: RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          StudentHeroCard(
            eyebrow: 'YOUR LOOP',
            title: 'Nothing important should slip by.',
            subtitle:
                'Tasks, forms, invites and campus moments in one calm place.',
            image: 'assets/student/student_workspace_hero.png',
            icon: Icons.notifications_active_outlined,
          ),
          const SizedBox(height: 24),
          if (_loading && _notifications.isEmpty)
            const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_notifications.isEmpty)
            const StudentEmptyState(
              title: 'You are all caught up. New updates will appear here.',
              icon: Icons.notifications_none_rounded,
            )
          else
            ..._notifications.map(_notificationCard),
        ],
      ),
    ),
  );

  Widget _notificationCard(Map<String, dynamic> notification) {
    final unread = !(notification['is_read'] ?? notification['read'] ?? false);
    final kind = notification['kind']?.toString() ?? 'Campus';
    final color = _colorFor(kind);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: unread ? () => _markRead(notification) : null,
        borderRadius: BorderRadius.circular(22),
        child: StudentSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .14),
                  shape: BoxShape.circle,
                ),
                child: Icon(_iconFor(kind), color: color),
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
                            kind,
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification['text']?.toString() ??
                          notification['desc']?.toString() ??
                          'You have a new UniLoop update.',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        height: 1.4,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap to mark as read',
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

  IconData _iconFor(String kind) {
    switch (kind.toLowerCase()) {
      case 'project':
        return Icons.rocket_launch_outlined;
      case 'form':
        return Icons.assignment_outlined;
      case 'team':
        return Icons.groups_outlined;
      case 'event':
        return Icons.event_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }

  Color _colorFor(String kind) {
    switch (kind.toLowerCase()) {
      case 'project':
        return AppColors.accent;
      case 'form':
        return AppColors.primary;
      case 'team':
        return const Color(0xFF9D86FF);
      case 'event':
        return const Color(0xFF49B7D8);
      default:
        return AppColors.textPrimary;
    }
  }
}
