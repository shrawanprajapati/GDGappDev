import 'package:flutter/material.dart';
import 'club_detail_page.dart';
import '../club/gdg_live.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CouncilClubsPage extends StatelessWidget {
  final String councilName;
  final List<Map<String, dynamic>> clubs;
  final Color themeColor;
  final SupabaseClient? client;

  const CouncilClubsPage({
    super.key,
    required this.councilName,
    required this.clubs,
    required this.themeColor,
    this.client,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Clubs & councils')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 44),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      councilName,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'IIT Indore  ·  ${clubs.length} ${clubs.length == 1 ? 'club' : 'clubs'}',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, box) {
                        final width = box.maxWidth >= 700
                            ? (box.maxWidth - 16) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            for (final club in clubs)
                              SizedBox(
                                width: width,
                                child:
                                    (club['id'] == 'gdg' ||
                                            club['id'] == gdgId) &&
                                        client != null
                                    ? GdgLive(
                                        client: client!,
                                        tile: (data) => tile(
                                          context,
                                          club,
                                          'GDG · ${data.clubName}',
                                          data.description,
                                          () => GdgLive(client: client),
                                        ),
                                      )
                                    : tile(
                                        context,
                                        club,
                                        club['name'],
                                        club['desc'] ??
                                            'Explore events and projects',
                                        () => ClubDetailPage(
                                          client: client,
                                          clubData: {
                                            ...club,
                                            'category': councilName,
                                            'color': themeColor,
                                          },
                                        ),
                                      ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget tile(
    BuildContext context,
    Map<String, dynamic> club,
    String name,
    String description,
    Widget Function() page,
  ) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: .18)),
      ),
      child: InkWell(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page())),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: .13),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(club['icon'], color: themeColor, size: 26),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_rounded, size: 21),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
