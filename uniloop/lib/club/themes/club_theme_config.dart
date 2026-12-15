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
        ClubEvent.fromRow(event),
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

// Campus dates use India Standard Time regardless of the device's time zone.
DateTime campusToday([DateTime? instant]) {
  final now = (instant ?? DateTime.now()).toUtc().add(
    const Duration(hours: 5, minutes: 30),
  );
  return DateTime.utc(now.year, now.month, now.day);
}

DateTime? campusDate(String date) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) return null;
  final parsed = DateTime.tryParse('${date}T00:00:00Z');
  return parsed?.toIso8601String().startsWith(date) == true ? parsed : null;
}

const campusMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

class ClubEvent {
  factory ClubEvent.fromRow(Map row) {
    String text(String key) =>
        row[key] is String ? (row[key] as String).trim() : '';
    final day = campusDate(text('date'));
    final rawTime = text('time');
    final clock = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(rawTime);
    final hour = int.tryParse(clock?[1] ?? '') ?? 0;
    return ClubEvent(
      id: text('id'),
      title: text('title'),
      date: day == null
          ? text('date')
          : '${day.day} ${campusMonths[day.month - 1]} ${day.year}',
      time: clock == null
          ? rawTime
          : '${hour % 12 == 0 ? 12 : hour % 12}:${clock[2]} ${hour < 12 ? "AM" : "PM"}',
      day: day,
      minutes: hour * 60 + (int.tryParse(clock?[2] ?? '') ?? 0),
      venue: text('venue'),
      registrationUrl: text('url'),
      category: text('category'),
      description: text('description'),
    );
  }

  const ClubEvent({
    required this.title,
    required this.date,
    required this.time,
    required this.venue,
    this.category = 'Event',
    this.registrations = 0,
    this.id = '',
    this.day,
    this.minutes = 0,
    this.description = '',
    this.registrationUrl = '',
  });

  final String title;
  final String date;
  final String time;
  final String venue;
  final String category;
  final int registrations;
  final String id;
  final DateTime? day;
  final int minutes;
  bool get isUpcoming => day == null || !day!.isBefore(campusToday());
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
