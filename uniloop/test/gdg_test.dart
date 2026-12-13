import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/club/gdg_live.dart';
import 'package:uniloop/club/gdg_editor.dart';
import 'package:uniloop/student/council_clubs_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/club/themes/gdg/gdg_club_page.dart';

class _Client extends Fake implements SupabaseClient {}

void main() {
  testWidgets('Editor preview and council adapt to phone and desktop', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 1440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 700));
      await tester.pumpWidget(
        const MaterialApp(
          home: CouncilClubsPage(
            councilName: 'Technical Council',
            themeColor: Colors.blue,
            clubs: [
              {
                'name': 'Programming Club',
                'icon': Icons.code,
                'desc': 'Campus coding',
              },
            ],
          ),
        ),
      );
      expect(find.text('Programming Club'), findsOneWidget);
      await tester.pumpWidget(
        MaterialApp(
          home: GdgEditor(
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
      expect(find.byTooltip('Edit GDG'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
  testWidgets(
    'Published GDG data renders on student page with admin editing gated',
    (tester) async {
      final data = gdgData({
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
      expect(find.byTooltip('Edit GDG'), findsNothing);
      var edited = false;
      await tester.pumpWidget(
        MaterialApp(
          home: GdgClubPage(data: data, onEdit: () => edited = true),
        ),
      );
      await tester.tap(find.byTooltip('Edit GDG'));
      expect(edited, isTrue);
    },
  );
}
