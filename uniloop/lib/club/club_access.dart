import 'package:supabase_flutter/supabase_flutter.dart';

import 'themes/club_theme_config.dart';
import 'club_directory_data.dart';

/// A page that a club administrator can open in the club portal.
class ClubAssignment {
  const ClubAssignment({
    required this.id,
    required this.name,
    required this.campus,
    required this.kind,
    this.localRow,
  });

  final String id;
  final String name;
  final String campus;
  final PageKind kind;

  /// Only populated for the offline demo preview. Live pages always come
  /// from Supabase.
  final Map<String, dynamic>? localRow;
}

/// Resolves club permissions without ever trusting a role stored in the app.
/// The final permission check is performed by Supabase RLS as well.
class ClubAccess {
  ClubAccess._();

  static List<ClubAssignment> demoAssignments() => [
    for (final row in officialClubDirectory)
      ClubAssignment(
        id: row['id'] as String,
        name: row['name'] as String,
        campus: 'IIT Indore',
        kind: PageKind.club,
        localRow: row,
      ),
    for (final row in officialCouncilDirectory)
      ClubAssignment(
        id: row['id'] as String,
        name: row['name'] as String,
        campus: 'IIT Indore',
        kind: PageKind.council,
        localRow: row,
      ),
  ];

  static Future<bool> isPageAdmin({
    required SupabaseClient client,
    required PageKind kind,
    required String id,
  }) async {
    final uid = client.auth.currentUser?.id;
    if (uid == null) return false;

    try {
      final explicitlyAssigned = await client
          .from(kind.assignments)
          .select(kind.foreignKey)
          .eq(kind.foreignKey, id)
          .eq('user_id', uid)
          .maybeSingle();
      if (explicitlyAssigned != null) return true;

      final collegeId = await _collegeIdForPage(client, kind, id);
      if (collegeId == null) return false;
      return await client
              .from('college_memberships')
              .select('college_id')
              .eq('user_id', uid)
              .eq('college_id', collegeId)
              .eq('role', 'admin')
              .eq('status', 'verified')
              .maybeSingle() !=
          null;
    } catch (_) {
      // A missing migration or an offline session must never grant access.
      return false;
    }
  }

  static Future<List<ClubAssignment>> assignments(SupabaseClient client) async {
    final uid = client.auth.currentUser?.id;
    if (uid == null) return [];

    final pages = <String, ClubAssignment>{};
    await _addExplicitAssignments(client, uid, pages);
    await _addVerifiedCollegeAssignments(client, uid, pages);
    return pages.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  static Future<void> _addExplicitAssignments(
    SupabaseClient client,
    String uid,
    Map<String, ClubAssignment> pages,
  ) async {
    for (final kind in PageKind.values) {
      try {
        final relation = kind == PageKind.club
            ? 'councils(colleges(name))'
            : 'colleges(name)';
        final rows = await client
            .from(kind.assignments)
            .select('${kind.table}!inner(id,name,$relation)')
            .eq('user_id', uid);
        for (final row in rows) {
          final page = row[kind.table] as Map<String, dynamic>;
          final parent = kind == PageKind.club ? page['councils'] : page;
          final colleges = parent['colleges'] as Map<String, dynamic>?;
          pages['${kind.name}:${page['id']}'] = ClubAssignment(
            id: page['id'] as String,
            name: page['name'] as String,
            kind: kind,
            campus: colleges?['name'] as String? ?? 'IIT Indore',
          );
        }
      } catch (_) {
        // Keep other assignment types available if one old schema is missing.
      }
    }
  }

  static Future<void> _addVerifiedCollegeAssignments(
    SupabaseClient client,
    String uid,
    Map<String, ClubAssignment> pages,
  ) async {
    try {
      final memberships = await client
          .from('college_memberships')
          .select('college_id')
          .eq('user_id', uid)
          .eq('role', 'admin')
          .eq('status', 'verified');
      final collegeIds = memberships
          .map((row) => row['college_id'] as String)
          .toSet()
          .toList();
      if (collegeIds.isEmpty) return;

      final colleges = await client
          .from('colleges')
          .select('id,name')
          .inFilter('id', collegeIds);
      final campusNames = <String, String>{
        for (final row in colleges) row['id'] as String: row['name'] as String,
      };
      final councils = await client
          .from('councils')
          .select('id,name,college_id')
          .inFilter('college_id', collegeIds);
      final councilIds = councils.map((row) => row['id'] as String).toList();

      for (final row in councils) {
        pages['council:${row['id']}'] = ClubAssignment(
          id: row['id'] as String,
          name: row['name'] as String,
          kind: PageKind.council,
          campus: campusNames[row['college_id']] ?? 'IIT Indore',
        );
      }
      if (councilIds.isEmpty) return;
      final clubs = await client
          .from('clubs')
          .select('id,name,council_id')
          .inFilter('council_id', councilIds);
      final councilCampus = <String, String>{
        for (final row in councils)
          row['id'] as String: campusNames[row['college_id']] ?? 'IIT Indore',
      };
      for (final row in clubs) {
        pages['club:${row['id']}'] = ClubAssignment(
          id: row['id'] as String,
          name: row['name'] as String,
          kind: PageKind.club,
          campus: councilCampus[row['council_id']] ?? 'IIT Indore',
        );
      }
    } catch (_) {
      // The app remains usable for explicitly assigned pages on older schemas.
    }
  }

  static Future<String?> _collegeIdForPage(
    SupabaseClient client,
    PageKind kind,
    String id,
  ) async {
    if (kind == PageKind.council) {
      final row = await client
          .from('councils')
          .select('college_id')
          .eq('id', id)
          .maybeSingle();
      return row?['college_id'] as String?;
    }
    final club = await client
        .from('clubs')
        .select('council_id')
        .eq('id', id)
        .maybeSingle();
    final councilId = club?['council_id'] as String?;
    if (councilId == null) return null;
    final council = await client
        .from('councils')
        .select('college_id')
        .eq('id', councilId)
        .maybeSingle();
    return council?['college_id'] as String?;
  }
}
