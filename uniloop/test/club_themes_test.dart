import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/club/club_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/club/themes/club_style.dart';
import 'package:uniloop/club/themes/club_theme_config.dart';
import 'package:uniloop/club/themes/club_page_factory.dart';
import 'package:uniloop/student/council_clubs_page.dart';

Map<String, dynamic> entry(ClubStyle style) => {
  'name': 'Example ${style.label}',
  'id': 'campus-${style.name}',
  'description': 'Campus activities',
  'theme_id': style.name,
  'events': [
    {
      'title': 'Campus meetup',
      'url': 'https://example.org/register',
      'date': 'Friday',
      'time': '6 PM',
      'venue': 'North campus',
    },
  ],
  'team': [
    {'name': 'Member', 'role': 'Coordinator'},
  ],
  'highlights': ['A campus event'],
  'links': {'Website': 'https://example.org'},
};
void main() {
  testWidgets('Only assigned admins can switch the live view, never a draft', (
    tester,
  ) async {
    final data = clubDataFromRow(entry(ClubStyle.stage));
    for (final preview in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: ClubPageFactory.buildPage(
            data: data,
            preview: preview,
            onEdit: preview ? () {} : null,
            onAddMember: () {},
            onAddEvent: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Student view'), findsNothing);
      expect(find.text('Admin view'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.text('Add member'), findsNothing);
      expect(find.text('Add event'), findsNothing);
    }
  });

  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Student view stays read-only through live page updates at $width',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 1100));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var edits = 0;
        var refreshes = 0;
        final isPhone = width == 320;
        final id = isPhone ? gdgId : 'iiti-technical';
        Future<void> show(
          ClubStyle style,
          String message, {
          bool assigned = true,
        }) async {
          final data = clubDataFromRow({
            ...entry(style),
            'id': id,
            'name': isPhone ? 'Google Developer Group' : 'Technical Council',
            'description': message,
            'events': [],
            'team': [],
          });
          await tester.pumpWidget(
            MaterialApp(
              theme: isPhone ? ThemeData.dark() : ThemeData.light(),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 1100),
                  textScaler: TextScaler.linear(isPhone ? 1.4 : 1),
                ),
                child: ClubPageFactory.buildPage(
                  data: data,
                  onRefresh: () => refreshes++,
                  onEdit: assigned ? () => edits++ : null,
                  onAddMember: assigned ? () => edits++ : null,
                  onAddEvent: assigned ? () => edits++ : null,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await show(
          isPhone ? ClubStyle.pixel : ClubStyle.circuit,
          'First version',
        );
        expect(find.text('Add member'), findsOneWidget);
        expect(find.text('Add event'), findsOneWidget);
        expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
        await tester.tap(find.text('Student view'));
        await tester.pumpAndSettle();
        expect(find.text('First version'), findsOneWidget);
        expect(find.byIcon(Icons.edit_outlined), findsNothing);
        expect(find.text('Add event'), findsNothing);
        expect(find.text('Add member'), findsNothing);
        await tester.tap(find.byTooltip('Refresh'));
        expect(refreshes, 1);
        await show(ClubStyle.orbit, 'Published from the other tab');
        expect(find.text('First version'), findsNothing);
        expect(find.text('Published from the other tab'), findsOneWidget);
        expect(
          tester.widget<ClubBanner>(find.byType(ClubBanner)).style,
          ClubStyle.orbit,
        );
        expect(find.byIcon(Icons.edit_outlined), findsNothing);
        expect(edits, 0);
        await tester.tap(find.text('Admin view'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.edit_outlined));
        expect(edits, 1);
        expect(find.text('Add member'), findsOneWidget);
        expect(find.text('Add event'), findsOneWidget);
        await show(
          ClubStyle.orbit,
          'Published from the other tab',
          assigned: false,
        );
        expect(find.text('Admin view'), findsNothing);
        expect(find.byIcon(Icons.edit_outlined), findsNothing);
      },
    );
  }
  for (final kind in PageKind.values) {
    testWidgets('Preview and publish a new theme for one ${kind.name}', (
      tester,
    ) async {
      final row = {
        ...entry(ClubStyle.terminal),
        'revision': 3,
        'events': [],
        'team': [],
        'links': {},
        'highlights': [],
      };
      final writes = <http.Request>[];
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'https://example.supabase.co',
          'test',
          httpClient: MockClient((request) async {
            if (request.method == 'GET') {
              expect(request.url.path, '/rest/v1/club_themes');
              expect(request.url.queryParameters['is_free'], 'eq.true');
              return http.Response(
                jsonEncode([
                  for (final style in ClubStyle.values)
                    {'id': style.name, 'name': style.label},
                ]),
                200,
                request: request,
              );
            }
            writes.add(request);
            return http.Response(
              jsonEncode({'id': row['id']}),
              200,
              request: request,
            );
          }),
        ),
      ))!;
      addTearDown(client.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ClubEditor(client: client, row: row, kind: kind),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNWidgets(12));
      await tester.ensureVisible(find.text('Orbit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Orbit'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Preview student page'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ClubBanner>(find.byType(ClubBanner)).style,
        ClubStyle.orbit,
      );
      expect(row['theme_id'], 'terminal');
      expect(writes, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();
      final request = writes.single;
      expect(request.method, 'PATCH');
      expect(request.url.path, '/rest/v1/${kind.table}');
      expect(request.url.queryParameters['id'], 'eq.campus-terminal');
      expect(request.url.queryParameters['revision'], 'eq.3');
      expect(jsonDecode(request.body)['theme_id'], 'orbit');
      expect(
        find.text('Could not publish. Check your connection and permissions.'),
        findsNothing,
      );
    });
  }
  testWidgets(
    'Every theme renders the saved contents in light and dark modes',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final width in [320.0, 1250.0]) {
        await tester.binding.setSurfaceSize(Size(width, 720));
        for (final style in ClubStyle.values) {
          final data = clubDataFromRow(entry(style), campus: 'Other campus');
          expect(data.style, style);
          await tester.pumpWidget(
            MaterialApp(
              theme: width == 320 ? ThemeData.dark() : ThemeData.light(),
              home: ClubPageFactory.buildPage(data: data, preview: true),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Other campus'), findsOneWidget);
          expect(find.text('Campus meetup'), findsOneWidget);
          expect(find.text('Register Now'), findsOneWidget);
          expect(find.text('GDG'), findsNothing);
          expect(find.text('Add member'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
  testWidgets('Council theme and club themes are independent', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 800.0, 1300.0]) {
      await tester.binding.setSurfaceSize(Size(width, 720));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CouncilClubsPage(
              council: entry(ClubStyle.sound),
              clubs: [
                entry(ClubStyle.orbit),
                entry(ClubStyle.terminal),
                entry(ClubStyle.stage),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<ClubBanner>(find.byType(ClubBanner))
            .map((b) => b.style),
        [ClubStyle.sound, ClubStyle.orbit, ClubStyle.terminal, ClubStyle.stage],
      );
      expect(tester.takeException(), isNull);
    }
  });
}
