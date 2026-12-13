import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'themes/club_theme_config.dart';
import 'themes/gdg/gdg_club_page.dart';
import 'gdg_editor.dart';

const gdgId = 'iiti-gdg';
const technicalId = 'iiti-technical';

ClubPageData gdgData(PostgrestMap row) {
  String field(Map item, String key) => item[key]?.toString() ?? '';
  return ClubPageData(
    clubId: 'gdg',
    clubName: row['name'],
    instituteName: 'IIT Indore',
    description: row['description'],
    events: [
      for (final event in (row['events'] as List).whereType<Map>())
        ClubEvent(
          title: field(event, 'title'),
          date: field(event, 'date'),
          time: field(event, 'time'),
          venue: field(event, 'venue'),
          registrationUrl: field(event, 'url'),
          category: field(event, 'category'),
          description: field(event, 'description'),
        ),
    ],
    team: [
      for (final member in (row['team'] as List).whereType<Map>())
        if (field(member, 'name').trim().isNotEmpty)
          ClubTeamMember(
            name: field(member, 'name'),
            role: field(member, 'role'),
            department: field(member, 'department'),
          ),
    ],
    pastHighlights: List<String>.from(row['highlights']),
    socialLinks: (row['links'] as Map).map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    ),
  );
}

class GdgLive extends StatefulWidget {
  const GdgLive({super.key, required this.client, this.tile});
  final SupabaseClient client;
  final Widget Function(ClubPageData)? tile;

  @override
  State<GdgLive> createState() => _GdgLiveState();
}

class _GdgLiveState extends State<GdgLive> {
  Stream<List<PostgrestMap>> watch() =>
      widget.client.from('clubs').stream(primaryKey: ['id']).eq('id', gdgId);
  late Stream<List<PostgrestMap>> stream = watch();
  late Future<bool> admin = checkAdmin();

  Future<bool> checkAdmin() async {
    final uid = widget.client.auth.currentUser?.id;
    if (uid == null) return false;
    return await widget.client
            .from('club_admins')
            .select('club_id')
            .eq('club_id', gdgId)
            .eq('user_id', uid)
            .maybeSingle() !=
        null;
  }

  void refresh() => setState(() {
    stream = watch();
    admin = checkAdmin();
  });

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: stream,
    builder: (context, snapshot) {
      final rows = snapshot.data;
      if (snapshot.hasError || rows == null || rows.isEmpty) {
        final status = snapshot.hasError || rows != null
            ? TextButton(
                onPressed: refresh,
                child: const Text('GDG unavailable · Retry'),
              )
            : const LinearProgressIndicator();
        return widget.tile != null
            ? status
            : Scaffold(
                appBar: AppBar(),
                body: Center(child: status),
              );
      }
      final row = rows.single;
      final data = gdgData(row);
      if (widget.tile != null) return widget.tile!(data);
      return FutureBuilder<bool>(
        future: admin,
        builder: (context, permission) => GdgClubPage(
          data: data,
          onRefresh: refresh,
          onEdit: permission.data != true
              ? null
              : () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          GdgEditor(client: widget.client, row: row),
                    ),
                  );
                  if (mounted) refresh();
                },
        ),
      );
    },
  );
}
