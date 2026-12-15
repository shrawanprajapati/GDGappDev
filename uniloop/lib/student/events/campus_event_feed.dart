import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../club/themes/club_style.dart';
import '../../club/themes/club_theme_config.dart';

class CampusEvent {
  CampusEvent(this.kind, PostgrestMap row, this.event)
    : host = row['name'],
      hostId = row['id'],
      style = ClubStyle.resolve(row['theme_id']);

  final PageKind kind;
  final String host, hostId;
  final ClubStyle style;
  final ClubEvent event;
  // Older published events used free text and had no ID.
  Object get key => (
    kind,
    hostId,
    event.id.isEmpty ? (event.title, event.date, event.time) : event.id,
  );

  Uri? get registration {
    final url = Uri.tryParse(event.registrationUrl);
    if (url == null ||
        url.scheme != 'https' ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty) {
      return null;
    }
    return url;
  }
}

/// One shared subscription per source for Home, the full list and event details.
class CampusEventFeed extends ChangeNotifier {
  factory CampusEventFeed.live(SupabaseClient client, String collegeId) =>
      CampusEventFeed(
        collegeId: collegeId,
        councils: () => client
            .from('councils')
            .stream(primaryKey: ['id'])
            .eq('college_id', collegeId),
        clubs: (ids) => client
            .from('clubs')
            .stream(primaryKey: ['id'])
            .inFilter('council_id', ids),
      );

  CampusEventFeed({
    required this.collegeId,
    required this.councils,
    required this.clubs,
  }) {
    reload();
  }
  final String collegeId;
  final Stream<List<PostgrestMap>> Function() councils;
  final Stream<List<PostgrestMap>> Function(List<String>) clubs;
  StreamSubscription<List<PostgrestMap>>? _councilSub, _clubSub;
  List<PostgrestMap> _councils = [], _clubs = [];
  List<String>? _ids;
  Timer? _midnight;
  bool loading = true;
  bool failed = false;
  List<CampusEvent> events = [];

  void reload() {
    _councilSub?.cancel();
    _clubSub?.cancel();
    _midnight?.cancel();
    _ids = null;
    _clubs = [];
    _councils = [];
    events = [];
    loading = true;
    failed = false;
    notifyListeners();
    _councilSub = councils().listen((rows) {
      _councils = rows.where((r) => r['college_id'] == collegeId).toList();
      final ids = _councils.map((r) => r['id'] as String).toList()..sort();
      if (listEquals(ids, _ids)) {
        _publish();
        return;
      }
      _ids = ids;
      _clubSub?.cancel();
      _clubs = [];
      loading = ids.isNotEmpty;
      if (ids.isNotEmpty) {
        _clubSub = clubs(ids).listen((rows) {
          _clubs = rows.where((r) => ids.contains(r['council_id'])).toList();
          loading = false;
          _publish();
        }, onError: _failed);
      }
      _publish();
    }, onError: _failed);
  }

  void _failed(Object error) {
    _councilSub?.cancel();
    _clubSub?.cancel();
    _midnight?.cancel();
    failed = true;
    loading = false;
    events = [];
    notifyListeners();
  }

  void _publish() {
    final now = DateTime.now().toUtc();
    final today = campusToday(now);
    _midnight?.cancel();
    _midnight = Timer(
      today.add(const Duration(hours: 18, minutes: 30)).difference(now),
      _publish,
    );
    final next = <CampusEvent>[];
    void add(PageKind kind, List<PostgrestMap> rows) {
      for (final row in rows) {
        for (final item in (row['events'] as List).whereType<Map>()) {
          final event = ClubEvent.fromRow(item);
          if (event.title.isNotEmpty && event.day?.isBefore(today) != true) {
            next.add(CampusEvent(kind, row, event));
          }
        }
      }
    }

    add(PageKind.council, _councils);
    add(PageKind.club, _clubs);
    next.sort((a, b) {
      final x = a.event, y = b.event;
      final byDay = (x.day ?? DateTime.utc(9999)).compareTo(
        y.day ?? DateTime.utc(9999),
      );
      if (byDay != 0) return byDay;
      final byTime = x.minutes.compareTo(y.minutes);
      if (byTime != 0) return byTime;
      return x.title.compareTo(y.title);
    });
    events = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _councilSub?.cancel();
    _clubSub?.cancel();
    super.dispose();
  }
}
