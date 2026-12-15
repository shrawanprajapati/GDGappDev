import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../club_live.dart';
import '../themes/club_theme_config.dart';
import '../../core/app_colors.dart';

class ClubEventsTab extends StatelessWidget {
  const ClubEventsTab({
    super.key,
    required this.client,
    this.localRow,
    required this.id,
    required this.kind,
    required this.campus,
    required this.addEvent,
  });
  final SupabaseClient? client;
  final Map<String, dynamic>? localRow;
  final String id, campus;
  final PageKind kind;
  final VoidCallback addEvent;

  @override
  Widget build(BuildContext context) => ClubLive(
    client: client,
    localRow: localRow,
    id: id,
    kind: kind,
    campus: campus,
    tile: (page) => ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Your events',
              style: TextStyle(
                color: ClubColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: page.style.color,
                foregroundColor: Colors.white,
              ),
              onPressed: addEvent,
              icon: const Icon(Icons.add),
              label: const Text('Create'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (page.events.isEmpty)
          const Text(
            'No events published yet.',
            style: TextStyle(color: ClubColors.textSecondary),
          ),
        for (final event in page.events)
          Card(
            color: ClubColors.surface,
            child: ListTile(
              textColor: ClubColors.textPrimary,
              leading: Icon(Icons.event_outlined, color: page.style.detail),
              title: Text(event.title),
              subtitle: Text(
                [
                  event.date,
                  event.time,
                  event.venue,
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
            ),
          ),
      ],
    ),
  );
}
