import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/club/club_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/student/events/campus_event_feed.dart';
import 'package:uniloop/student/events/student_events_page.dart';
import 'package:uniloop/club/themes/club_theme_config.dart';

typedef Rows = List<Map<String, dynamic>>;

Map<String, dynamic> event(
  String title, {
  String date = '2099-10-12',
  String time = '18:00',
  String category = 'Workshop',
  String url = '',
}) => {
  'id': '1',
  'title': title,
  'date': date,
  'time': time,
  'category': category,
  'url': url,
  'venue': 'Lecture Hall',
  'description': 'Open session',
};

Map<String, dynamic> council(Rows events) => {
  'id': 'technical',
  'college_id': 'iiti',
  'theme_id': 'circuit',
  'name': 'Technical Council',
  'events': events,
};
Map<String, dynamic> club(Rows events) => {
  'id': 'gdg',
  'council_id': 'technical',
  'theme_id': 'pixel',
  'name': 'GDG',
  'events': events,
};

void main() {
  for (final kind in PageKind.values) {
    testWidgets(
      'Publishing a ${kind.name} event updates Home only after save',
      (tester) async {
        final councils = StreamController<Rows>.broadcast();
        final clubs = StreamController<Rows>.broadcast();
        final feed = CampusEventFeed(
          collegeId: 'iiti',
          councils: () => councils.stream,
          clubs: (_) => clubs.stream,
        );
        final row = {
          ...(kind == PageKind.club ? club([]) : council([])),
          'description': 'Campus host',
          'revision': 1,
          'team': [],
          'highlights': [],
          'links': {},
        };
        final writes = <http.Request>[];
        final client = (await tester.runAsync(
          () => Future.value(
            SupabaseClient(
              'https://example.supabase.co',
              'test',
              httpClient: MockClient((request) async {
                if (request.method == 'GET') {
                  return http.Response('[]', 200, request: request);
                }
                writes.add(request);
                final updated = {
                  ...row,
                  ...(jsonDecode(request.body) as Map<String, dynamic>),
                };
                (kind == PageKind.club ? clubs : councils).add([updated]);
                return http.Response(
                  jsonEncode({'id': row['id']}),
                  200,
                  request: request,
                );
              }),
            ),
          ),
        ))!;
        addTearDown(client.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EventSection(feed: feed),
              floatingActionButton: Builder(
                builder: (context) => FloatingActionButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClubEditor(
                        client: client,
                        row: row,
                        kind: kind,
                        add: ClubAddition.event,
                      ),
                    ),
                  ),
                  child: const Icon(Icons.add),
                ),
              ),
            ),
          ),
        );
        councils.add([council([])]);
        await tester.pump();
        clubs.add([club([])]);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        for (final field in {
          'Event title': 'New meetup',
          'Category': 'Talk',
          'Venue': 'Main hall',
          'Registration URL': 'https://example.org/register',
        }.entries) {
          await tester.enterText(
            find.widgetWithText(TextFormField, field.key),
            field.value,
          );
        }
        for (final label in ['Date', 'Time (IST)']) {
          final field = find.widgetWithText(TextFormField, label);
          await tester.ensureVisible(field);
          await tester.pumpAndSettle();
          await tester.tap(field);
          await tester.pumpAndSettle();
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byTooltip('Preview student page'));
        await tester.pumpAndSettle();
        expect(find.text('Page preview'), findsOneWidget);
        expect(writes, isEmpty);
        expect(feed.events, isEmpty);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Publish'));
        await tester.pumpAndSettle();
        expect(writes.single.url.path, '/rest/v1/${kind.table}');
        expect(find.text('New meetup'), findsOneWidget);
        expect(feed.events.single.event.day, campusToday());
        expect(feed.events.single.event.time, '6:00 PM');
        expect(feed.events.single.event.id, isNotEmpty);
        expect(feed.events.single.registration?.host, 'example.org');
        await tester.pumpWidget(const SizedBox());
        feed.dispose();
        await clubs.close();
        await councils.close();
      },
    );
  }

  test('Event cutoff is midnight in India', () {
    expect(
      campusToday(DateTime.utc(2026, 12, 14, 18, 29)),
      DateTime.utc(2026, 12, 14),
    );
    expect(
      campusToday(DateTime.utc(2026, 12, 14, 18, 30)),
      DateTime.utc(2026, 12, 15),
    );
    expect(campusDate('2026-02-30'), isNull);
    expect(ClubEvent.fromRow(event('Night', time: '00:15')).time, '12:15 AM');
    expect(ClubEvent.fromRow(event('Noon', time: '12:00')).time, '12:00 PM');
  });
  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Live campus events follow club and council changes at $width',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final councils = StreamController<Rows>.broadcast();
        final clubs = StreamController<Rows>.broadcast();
        List<String>? subscribedIds;
        final feed = CampusEventFeed(
          collegeId: 'iiti',
          councils: () => councils.stream,
          clubs: (ids) {
            subscribedIds = ids;
            return clubs.stream;
          },
        );
        addTearDown(() async {
          await clubs.close();
          await councils.close();
        });
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: EventSection(feed: feed)),
            ),
          ),
        );
        councils.add([
          council([]),
          {
            ...council([event('Hidden council')]),
            'college_id': 'other',
            'id': 'hidden',
          },
        ]);
        await tester.pump();
        expect(subscribedIds, ['technical']);
        clubs.add([
          club([event('Old event', date: '2020-01-01')]),
          {
            ...club([event('Hidden event')]),
            'council_id': 'hidden',
          },
        ]);
        await tester.pumpAndSettle();
        expect(find.textContaining('No upcoming events'), findsOneWidget);
        councils.add([
          council([event('Open mic', category: 'Culture')]),
        ]);
        clubs.add([
          club([
            event(
              'Build night',
              time: '09:00',
              url: 'https://example.org/register',
            ),
          ]),
        ]);
        await tester.pumpAndSettle();
        expect(feed.events.map((e) => e.event.title), [
          'Build night',
          'Open mic',
        ]);
        expect(find.text('GDG'), findsOneWidget);
        expect(find.text('Technical Council'), findsOneWidget);
        await tester.tap(find.text('Build night'));
        await tester.pumpAndSettle();
        expect(find.text('Register now'), findsOneWidget);
        clubs.add([
          club([event('Moved', url: 'javascript:alert(0)')]),
        ]);
        await tester.pumpAndSettle();
        expect(find.text('Moved'), findsWidgets);
        expect(find.text('Register now'), findsNothing);
        clubs.add([club([])]);
        await tester.pumpAndSettle();
        expect(find.text('This event is no longer available.'), findsOneWidget);
        Navigator.pop(
          tester.element(find.text('This event is no longer available.')),
        );
        await tester.pumpAndSettle();
        clubs.add([
          club([event('Kotlin')]),
        ]);
        await tester.pumpAndSettle();
        await tester.tap(find.text('See all'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Culture'));
        await tester.pumpAndSettle();
        expect(find.text('Kotlin'), findsNothing);
        expect(find.text('Open mic'), findsOneWidget);
        councils.add([council([])]);
        await tester.pumpAndSettle();
        expect(find.text('Kotlin'), findsOneWidget);
        councils.add([]);
        await tester.pumpAndSettle();
        expect(find.textContaining('No upcoming events'), findsOneWidget);
        expect(clubs.hasListener, isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        feed.dispose();
      },
    );
  }
}
