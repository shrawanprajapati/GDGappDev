import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../club_live.dart';
import '../themes/club_theme_config.dart';

/// The portal and the student directory share the same live page and editor.
class ClubProfileTab extends StatelessWidget {
  const ClubProfileTab({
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
  Widget build(BuildContext context) => ClubLive(
    client: client,
    localRow: localRow,
    id: id,
    kind: kind,
    campus: campus,
  );
}
