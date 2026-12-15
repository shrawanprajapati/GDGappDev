// lib/role_data/role_data.dart
/// What the universal search works with.
class SearchItem {
  const SearchItem({
    required this.id, // optional – useful for navigation later
    required this.type, // e.g. Event, Member, Project
    required this.title,
    required this.subtitle,
    this.extra, // any extra payload you need
  });

  final String id;
  final String type; // free‑form string – you can use an enum if you like
  final String title;
  final String subtitle;
  final dynamic extra;
}

class RoleMockData {
  // Search content must come from the connected portal data source. Keeping
  // these collections empty prevents stale demo records from appearing in a
  // live account until each role has a real search feed.
  static const List<SearchItem> clubItems = <SearchItem>[];
  static const List<SearchItem> studentItems = <SearchItem>[];
  static const List<SearchItem> adminItems = <SearchItem>[];
  static const List<SearchItem> alumniItems = <SearchItem>[];
  static const List<SearchItem> industryItems = <SearchItem>[];
  static const List<SearchItem> professorItems = <SearchItem>[];
}
