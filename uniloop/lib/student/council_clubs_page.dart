import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../club/club_live.dart';
import '../club/themes/club_style.dart';
import '../club/themes/club_theme_config.dart';
import '../club/club_directory_data.dart';
import 'club_detail_page.dart';

class CampusCouncils extends StatelessWidget {
  const CampusCouncils({
    super.key,
    required this.client,
    required this.collegeId,
    required this.campus,
  });
  final SupabaseClient? client;
  final String? collegeId;
  final String campus;

  @override
  Widget build(BuildContext context) {
    final backend = client;
    final id = collegeId;
    if (backend == null || id == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('IIT Indore Gymkhana · demo directory'),
          ),
          for (final council in officialCouncilDirectory)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                ClubStyle.resolve(council['theme_id']).icon,
                color: ClubStyle.resolve(council['theme_id']).accent(context),
              ),
              title: Text(council['name'] as String),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DemoCouncilDirectory(
                    councilId: council['id'] as String,
                    campus: campus,
                  ),
                ),
              ),
            ),
        ],
      );
    }
    return _DirectoryStream(
      client: backend,
      kind: PageKind.council,
      parentId: id,
      builder: (context, rows) => Column(
        children: [
          for (final row in rows)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                ClubStyle.resolve(row['theme_id']).icon,
                color: ClubStyle.resolve(row['theme_id']).accent(context),
              ),
              title: Text(row['name']),
              onTap: () {
                final nav = Navigator.of(context);
                nav.pop();
                nav.push(
                  MaterialPageRoute(
                    builder: (_) => CouncilDirectory(
                      client: backend,
                      councilId: row['id'],
                      collegeId: id,
                      campus: campus,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class DemoCouncilDirectory extends StatelessWidget {
  const DemoCouncilDirectory({
    super.key,
    required this.councilId,
    required this.campus,
  });

  final String councilId;
  final String campus;

  @override
  Widget build(BuildContext context) {
    final council = officialCouncilDirectory.firstWhere(
      (row) => row['id'] == councilId,
    );
    final clubs = officialClubDirectory
        .where((row) => row['council_id'] == councilId)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Clubs & councils')),
      body: SafeArea(
        child: CouncilClubsPage(council: council, clubs: clubs, campus: campus),
      ),
    );
  }
}

// Keep one filtered subscription for each list, independent of its size.
class _DirectoryStream extends StatefulWidget {
  const _DirectoryStream({
    required this.client,
    required this.kind,
    required this.parentId,
    required this.builder,
  });
  final SupabaseClient client;
  final PageKind kind;
  final String parentId;
  final Widget Function(BuildContext, List<PostgrestMap>) builder;
  @override
  State<_DirectoryStream> createState() => _DirectoryStreamState();
}

class _DirectoryStreamState extends State<_DirectoryStream> {
  Stream<List<PostgrestMap>> watch() => widget.client
      .from(widget.kind.table)
      .stream(primaryKey: ['id'])
      .eq(
        widget.kind == PageKind.council ? 'college_id' : 'council_id',
        widget.parentId,
      )
      .order('name');
  late Stream<List<PostgrestMap>> stream = watch();
  @override
  void didUpdateWidget(_DirectoryStream oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.client != widget.client ||
        oldWidget.kind != widget.kind ||
        oldWidget.parentId != widget.parentId) {
      stream = watch();
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    key: ObjectKey(stream),
    stream: stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: TextButton.icon(
            onPressed: () => setState(() => stream = watch()),
            icon: const Icon(Icons.refresh),
            label: const Text('Directory unavailable · Retry'),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: LinearProgressIndicator());
      }
      if (snapshot.data!.isEmpty && widget.kind == PageKind.council) {
        return const Center(child: Text('No councils published yet.'));
      }
      return widget.builder(context, snapshot.data!);
    },
  );
}

class CouncilDirectory extends StatelessWidget {
  const CouncilDirectory({
    super.key,
    required this.client,
    required this.collegeId,
    required this.councilId,
    required this.campus,
  });
  final SupabaseClient client;
  final String collegeId, councilId, campus;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Clubs & councils')),
    body: SafeArea(
      child: _DirectoryStream(
        client: client,
        kind: PageKind.council,
        parentId: collegeId,
        builder: (context, councils) {
          final council = councils
              .where((r) => r['id'] == councilId)
              .firstOrNull;
          if (council == null) {
            return const Center(child: Text('Council unavailable'));
          }
          return _DirectoryStream(
            client: client,
            kind: PageKind.club,
            parentId: councilId,
            builder: (context, clubs) => CouncilClubsPage(
              client: client,
              council: council,
              clubs: clubs,
              campus: campus,
            ),
          );
        },
      ),
    ),
  );
}

class CouncilClubsPage extends StatelessWidget {
  const CouncilClubsPage({
    super.key,
    required this.council,
    required this.clubs,
    this.client,
    this.campus = 'IIT Indore',
  });
  final PostgrestMap council;
  final List<PostgrestMap> clubs;
  final SupabaseClient? client;
  final String campus;
  @override
  Widget build(BuildContext context) {
    final style = ClubStyle.resolve(council['theme_id']);
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClubBanner(
                  style: style,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campus,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FractionallySizedBox(
                          widthFactor: .75,
                          child: Text(
                            council['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: style.color,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClubLive(
                                client: client,
                                localRow: council,
                                id: council['id'],
                                kind: PageKind.council,
                                campus: campus,
                              ),
                            ),
                          ),
                          label: const Text('Council page'),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Clubs & teams · ${clubs.length}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                if (clubs.isEmpty) const Text('No clubs published yet.'),
                LayoutBuilder(
                  builder: (context, box) {
                    final columns =
                        box.maxWidth >= 960 &&
                            clubs.length >= 3 &&
                            clubs.length != 4
                        ? 3
                        : box.maxWidth >= 590 && clubs.length >= 2
                        ? 2
                        : 1;
                    return Column(
                      spacing: 16,
                      children: [
                        for (
                          int start = 0;
                          start < clubs.length;
                          start += columns
                        )
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 16,
                              children: [
                                for (int i = start; i < start + columns; i++)
                                  Expanded(
                                    child: i < clubs.length
                                        ? _tile(context, clubs[i])
                                        : const SizedBox(),
                                  ),
                              ],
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
    );
  }

  Widget _tile(BuildContext context, PostgrestMap club) {
    final style = ClubStyle.resolve(club['theme_id']);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radius),
        side: BorderSide(color: style.accent(context).withValues(alpha: .35)),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ClubDetailPage(
              client: client,
              clubData: club,
              campus: campus,
              localPreview: client == null,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClubBanner(
                style: style,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(style.icon, size: 34),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        club['id'] == gdgId
                            ? 'GDG · ${club['name']}'
                            : club['name'],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_outward,
                      size: 20,
                      color: style.accent(context),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                child: Text(
                  club['description'],
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
