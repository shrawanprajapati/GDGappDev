import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/club/themes/club_theme_config.dart';
import 'package:uniloop/club/club_editor.dart';
import 'package:uniloop/student/council_clubs_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/club/themes/gdg/gdg_club_page.dart';
import 'package:uniloop/student/club_detail_page.dart';
import 'package:uniloop/club/themes/gdg/gdg_colors.dart';

class _Client extends Fake implements SupabaseClient {}

void main() {
  testWidgets(
    'Original GDG sections survive narrow screens and dark app mode',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(320, 600));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 600),
              textScaler: TextScaler.linear(1.4),
            ),
            child: GdgClubPage(
              data: clubDataFromRow({
                'name': 'GDG Test',
                'description': 'Test club',
                'events': [
                  {'title': 'Workshop A'},
                  {'title': 'Workshop B'},
                ],
                'team': [
                  {'name': 'Example Member', 'role': 'Lead'},
                ],
                'highlights': ['Test Highlight'],
                'links': {'Website': 'https://example.org'},
              }),
            ),
          ),
        ),
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        const GdgPalette(true).background,
      );
      expect(find.text('Workshop A'), findsOneWidget);
      for (final title in [
        'About Us',
        'Upcoming Events',
        'Our Team',
        'Past Highlights',
        'Connect With Us',
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Register Now'), findsNothing);
    },
  );

  testWidgets('The published roster and palette update without a new route', (
    tester,
  ) async {
    Future<void> show(
      List<Map<String, String>> team,
      Brightness brightness,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: GdgClubPage(
            data: clubDataFromRow({
              'name': 'GDG',
              'description': 'Club',
              'team': team,
              'events': [],
              'highlights': [],
              'links': {},
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show([
      {'name': 'First', 'role': 'Lead'},
      {'name': '  '},
    ], Brightness.light);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const GdgPalette(false).background,
    );
    expect(find.text('First'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Add member'), findsNothing);
    await show([
      {'name': 'Second', 'role': 'Coordinator'},
    ], Brightness.dark);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const GdgPalette(true).background,
    );
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await show([], Brightness.dark);
    for (final value in ['Our Team', 'Team', 'Second', 'Members', '0']) {
      expect(find.text(value), findsNothing);
    }
  });

  testWidgets('Offline GDG never displays example members', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ClubDetailPage(clubData: {'id': 'gdg'})),
    );
    expect(find.textContaining('Connect to UniLoop'), findsOneWidget);
    expect(find.byType(GdgClubPage), findsNothing);
  });

  testWidgets('Add member opens a draft, and removal clears the preview', (
    tester,
  ) async {
    final row = <String, dynamic>{
      'name': 'GDG',
      'description': 'Club',
      'team': [],
      'events': [],
      'highlights': [],
      'links': {},
    };
    await tester.pumpWidget(
      MaterialApp(
        home: ClubEditor(client: _Client(), row: row, add: ClubAddition.member),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Test member',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Role'), 'Lead');
    await tester.tap(find.byTooltip('Preview student page'));
    await tester.pumpAndSettle();
    expect(find.text('Test member'), findsOneWidget);
    expect(find.text('Add member'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Remove member'));
    await tester.tap(find.byTooltip('Remove member'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Preview student page'));
    await tester.pumpAndSettle();
    expect(find.text('Our Team'), findsNothing);
    expect(row['team'], isEmpty);
  });

  testWidgets('Editor preview and council adapt to phone and desktop', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 1440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 700));
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CouncilClubsPage(
              council: {
                'name': 'Technical Council',
                'id': 'iiti-technical',
                'theme_id': 'circuit',
              },
              clubs: [
                {
                  'name': 'Programming Club',
                  'theme_id': 'terminal',
                  'description': 'Campus coding',
                },
              ],
            ),
          ),
        ),
      );
      expect(find.text('Programming Club'), findsOneWidget);
      await tester.pumpWidget(
        MaterialApp(
          home: ClubEditor(
            client: _Client(),
            row: {
              'name': 'Google Developer Group',
              'description': 'About our club',
              'events': [],
              'team': [],
              'highlights': [],
              'links': {},
            },
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Draft GDG');
      await tester.tap(find.byTooltip('Preview student page'));
      await tester.pumpAndSettle();
      expect(find.text('Draft GDG'), findsOneWidget);
      expect(find.text('Page preview'), findsOneWidget);
      expect(find.textContaining('No upcoming events'), findsOneWidget);
      expect(find.byTooltip('Edit GDG'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
  testWidgets(
    'Published GDG data renders on student page with admin editing gated',
    (tester) async {
      final data = clubDataFromRow({
        'name': 'GDG Campus',
        'description': 'New description',
        'events': [
          {
            'title': 'Flutter lab',
            'category': 'Workshop',
            'date': 'December 19',
            'time': '6 PM',
            'venue': 'Lecture hall',
            'url': 'https://example.org/register',
          },
        ],
        'team': [
          {'name': 'Ada', 'role': 'Lead', 'department': 'CSE'},
        ],
        'highlights': ['Hackathon'],
        'links': {'Website': 'https://example.org'},
      });
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final width in [320.0, 800.0, 1440.0]) {
        await tester.binding.setSurfaceSize(Size(width, 700));
        await tester.pumpWidget(MaterialApp(home: GdgClubPage(data: data)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('GDG Campus'), findsOneWidget);
      expect(find.text('Flutter lab'), findsOneWidget);
      expect(find.text('Register Now'), findsOneWidget);
      expect(find.text('CSE'), findsOneWidget);
      expect(find.text('Hackathon'), findsOneWidget);
      expect(find.text('Website'), findsOneWidget);
      expect(find.byTooltip('Edit GDG'), findsNothing);
      var edited = false;
      var refreshed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: GdgClubPage(
            data: data,
            onEdit: () => edited = true,
            onRefresh: () => refreshed = true,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Edit GDG'));
      expect(edited, isTrue);
      await tester.tap(find.byTooltip('Refresh'));
      expect(refreshed, isTrue);
    },
  );
}
