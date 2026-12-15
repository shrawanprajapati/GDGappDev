import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../club/club_live.dart';
import '../club/themes/club_theme_config.dart';

class ClubDetailPage extends StatelessWidget {
  const ClubDetailPage({
    super.key,
    required this.clubData,
    this.client,
    this.localPreview = false,
    this.campus = 'IIT Indore',
  });
  final Map<String, dynamic> clubData;
  final SupabaseClient? client;
  final bool localPreview;
  final String campus;

  @override
  Widget build(BuildContext context) {
    final id = clubData['id'];
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Club unavailable')),
      );
    }
    return ClubLive(
      client: client,
      localRow: localPreview ? clubData : null,
      id: id == 'gdg' ? gdgId : id,
      campus: campus,
    );
  }
}
