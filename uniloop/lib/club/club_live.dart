import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'themes/club_theme_config.dart';
import 'themes/club_page_factory.dart';
import 'club_editor.dart';

class ClubLive extends StatefulWidget {
  const ClubLive({
    super.key,
    required this.client,
    this.tile,
    required this.id,
    this.kind = PageKind.club,
    this.campus = "IIT Indore",
  });
  final SupabaseClient? client;
  final String id, campus;
  final PageKind kind;
  final Widget Function(ClubPageData)? tile;

  @override
  State<ClubLive> createState() => _ClubLiveState();
}

class _ClubLiveState extends State<ClubLive> {
  Stream<List<PostgrestMap>> watch() => widget.client!
      .from(widget.kind.table)
      .stream(primaryKey: ['id'])
      .eq('id', widget.id);
  late Stream<List<PostgrestMap>> stream = watch();
  late Future<bool> admin = checkAdmin();

  Future<bool> checkAdmin() async {
    final client = widget.client!;
    final uid = client.auth.currentUser?.id;
    if (uid == null) return false;
    return await client
            .from(widget.kind.assignments)
            .select(widget.kind.foreignKey)
            .eq(widget.kind.foreignKey, widget.id)
            .eq('user_id', uid)
            .maybeSingle() !=
        null;
  }

  @override
  void didUpdateWidget(ClubLive oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.client != widget.client ||
            oldWidget.id != widget.id ||
            oldWidget.kind != widget.kind) &&
        widget.client != null) {
      stream = watch();
      admin = checkAdmin();
    }
  }

  void refresh() => setState(() {
    stream = watch();
    admin = checkAdmin();
  });

  @override
  Widget build(BuildContext context) {
    final client = widget.client;
    if (client == null) {
      const message = Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Connect to UniLoop to view the live club page.',
          textAlign: TextAlign.center,
        ),
      );
      return widget.tile != null
          ? message
          : Scaffold(
              appBar: AppBar(title: const Text('Clubs')),
              body: const Center(child: message),
            );
    }
    return StreamBuilder(
      key: ValueKey((client, widget.id, widget.kind)),
      stream: stream,
      builder: (context, snapshot) {
        final rows = snapshot.data;
        if (snapshot.hasError || rows == null || rows.isEmpty) {
          final status = snapshot.hasError || rows != null
              ? TextButton(
                  onPressed: refresh,
                  child: const Text('Page unavailable · Retry'),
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
        final data = clubDataFromRow(row, campus: widget.campus);
        if (widget.tile != null) return widget.tile!(data);
        return FutureBuilder<bool>(
          future: admin,
          builder: (context, permission) {
            final canEdit =
                permission.connectionState == ConnectionState.done &&
                permission.data == true;
            Future<void> edit([ClubAddition? add]) async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClubEditor(
                    client: client,
                    row: row,
                    add: add,
                    kind: widget.kind,
                    campus: widget.campus,
                  ),
                ),
              );
              if (mounted && widget.client == client) refresh();
            }

            return ClubPageFactory.buildPage(
              data: data,
              onRefresh: refresh,
              onEdit: canEdit ? edit : null,
              onAddEvent: canEdit ? () => edit(ClubAddition.event) : null,
              onAddMember: canEdit ? () => edit(ClubAddition.member) : null,
            );
          },
        );
      },
    );
  }
}
