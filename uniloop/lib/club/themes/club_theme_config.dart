import 'package:flutter/material.dart';

import 'club_style.dart';

const gdgId = 'iiti-gdg';

enum PageKind {
  club('clubs', 'club_admins', 'club_id'),
  council('councils', 'council_admins', 'council_id');

  const PageKind(this.table, this.assignments, this.foreignKey);
  final String table, assignments, foreignKey;
}

ClubPageData clubDataFromRow(
  Map<String, dynamic> row, {
  String campus = 'IIT Indore',
}) {
  String field(Map item, String key) => item[key]?.toString().trim() ?? '';
  return ClubPageData(
    clubId: row['id'] ?? gdgId,
    style: ClubStyle.resolve(
      row['theme_id'] ??
          (row['id'] == null || row['id'] == gdgId ? 'pixel' : 'network'),
    ),
    clubName: row['name'],
    instituteName: campus,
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
        if (field(member, 'name').isNotEmpty)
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

/// Data model describing a club for the public-facing page.
class ClubPageData {
  const ClubPageData({
    required this.clubId,
    required this.clubName,
    required this.instituteName,
    required this.description,
    this.style = ClubStyle.network,
    this.logoIcon,
    this.accentColor,
    this.events = const [],
    this.team = const [],
    this.socialLinks = const {},
    this.pastHighlights = const [],
  });

  final ClubStyle style;
  final String clubId;
  final String clubName;
  final String instituteName;
  final String description;
  final IconData? logoIcon;
  final Color? accentColor;
  final List<ClubEvent> events;
  final List<ClubTeamMember> team;
  final Map<String, String> socialLinks; // e.g. {'github': 'https://...'}
  final List<String> pastHighlights;
}

class ClubEvent {
  const ClubEvent({
    required this.title,
    required this.date,
    required this.time,
    required this.venue,
    this.category = 'Event',
    this.registrations = 0,
    this.isUpcoming = true,
    this.description = '',
    this.registrationUrl = '',
  });

  final String title;
  final String date;
  final String time;
  final String venue;
  final String category;
  final int registrations;
  final bool isUpcoming;
  final String registrationUrl;
  final String description;
}

class ClubTeamMember {
  const ClubTeamMember({
    required this.name,
    required this.role,
    this.department = '',
  });

  final String name;
  final String role;
  final String department;
}
