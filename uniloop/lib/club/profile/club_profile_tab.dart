import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../gdg_live.dart';

/// The portal and the student directory share the same live page and editor.
class ClubProfileTab extends StatelessWidget {
  const ClubProfileTab({super.key, this.client});
  final SupabaseClient? client;

  @override
  Widget build(BuildContext context) => GdgLive(client: client);
}
