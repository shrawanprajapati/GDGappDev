import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../club_live.dart';
import '../themes/club_theme_config.dart';

class ClubHomeTab extends StatelessWidget {
  const ClubHomeTab({
    super.key,
    this.client,
    this.localRow,
    required this.id,
    required this.kind,
    required this.campus,
  });
  final SupabaseClient? client;
  final Map<String, dynamic>? localRow;
  final String id, campus;
  final PageKind kind;

  @override
  Widget build(BuildContext context) {
    return ClubLive(
      client: client,
      localRow: localRow,
      id: id,
      kind: kind,
      campus: campus,
      tile: (club) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              club.clubName,
              style: const TextStyle(
                color: ClubColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              club.description,
              style: const TextStyle(color: ClubColors.textSecondary),
            ),
            const SizedBox(height: 20),
            Row(
              spacing: 12,
              children: [
                if (club.events.isNotEmpty)
                  _buildStatCard(
                    'Events',
                    club.events.length.toString(),
                    club.style.detail,
                  ),
                if (club.team.isNotEmpty)
                  _buildStatCard(
                    'Team',
                    club.team.length.toString(),
                    club.style.detail,
                  ),
              ],
            ),
            for (final event in club.events)
              ListTile(
                title: Text(event.title),
                subtitle: Text(
                  [
                    event.date,
                    event.time,
                    event.venue,
                  ].where((s) => s.isNotEmpty).join(' · '),
                ),
                textColor: ClubColors.textPrimary,
              ),
            const SizedBox(height: 20),
            _buildActionButton(
              context,
              kind == PageKind.council ? 'View council page' : 'View club page',
              Icons.open_in_new,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClubLive(
                    client: client,
                    localRow: localRow,
                    id: id,
                    kind: kind,
                    campus: campus,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: ClubColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: ClubColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ClubColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: ClubColors.accent),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                color: ClubColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              color: ClubColors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
