import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/auth/campus_access.dart';
import 'package:uniloop/student/events/campus_event_feed.dart';
import 'dart:async';

void main() {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  test(
    'Visitor can discover IIT Indore without private table access',
    () async {
      expect(validConfig(url, key), isTrue);
      final client = SupabaseClient(url, key);
      addTearDown(client.dispose);
      expect(
        await client.rpc(
          'read_portfolio',
          params: {'p_handle': 'uniloop-check-visitor-9f2d'},
        ),
        isNull,
      );
      await expectLater(
        client.from('student_portfolios').select('draft').limit(0),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      final college = await client
          .from('colleges')
          .select('id,name')
          .eq('slug', 'iiti')
          .single();
      expect(college['name'], 'IIT Indore');
      final club = await client
          .from('clubs')
          .select('name,councils(name,colleges(slug))')
          .eq('id', 'iiti-gdg')
          .single();
      expect(club['councils']['colleges']['slug'], 'iiti');
      expect(club['name'], isNotEmpty);
      final themes = await client
          .from('club_themes')
          .select('id')
          .eq('is_free', true);
      final ids = themes.map((t) => t['id']).toSet();
      final councils = await client
          .from('councils')
          .select('id,theme_id,clubs(id,theme_id)')
          .eq('college_id', college['id']);
      expect(
        councils.map((row) => row['id']),
        containsAll([
          'iiti-technical',
          'iiti-cultural',
          'iiti-sports',
          'iiti-association',
        ]),
      );
      final groups = councils
          .expand((row) => (row['clubs'] as List).cast<Map>())
          .toList();
      expect(groups.length, greaterThanOrEqualTo(12));
      final loaded = Completer<void>();
      final feed = CampusEventFeed.live(client, college['id']);
      addTearDown(feed.dispose);
      feed.addListener(() {
        if (!feed.loading && !loaded.isCompleted) loaded.complete();
      });
      await loaded.future.timeout(const Duration(seconds: 15));
      expect(feed.failed, isFalse);
      final hosts = {...councils, ...groups}.map((row) => row['id']).toSet();
      for (final event in feed.events) {
        expect(hosts, contains(event.hostId));
      }
      for (final row in [...councils, ...groups]) {
        expect(ids, contains(row['theme_id']));
      }
      await expectLater(
        client.from('council_admins').select().limit(0),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      await expectLater(
        client.rpc('my_student_access'),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      for (final table in ['profiles', 'college_memberships', 'club_admins']) {
        await expectLater(
          client.from(table).select().limit(0),
          throwsA(
            isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
          ),
        );
      }
    },
    skip: url.isEmpty && key.isEmpty,
  );
}
