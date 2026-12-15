import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/main.dart';
import 'package:uniloop/student/portfolio/portfolio.dart';
import 'package:uniloop/student/portfolio/portfolio_editor.dart';
import 'package:uniloop/student/portfolio/portfolio_view.dart';

const student = {
  'name': 'Ada Kumar',
  'collegeName': 'IIT Indore',
  'skills': ['Dart'],
  'projects': [
    {
      'title': 'UniLoop',
      'desc': 'Campus app',
      'tech': 'Flutter',
      'email': 'hidden',
    },
  ],
  'email': 'private',
  'rollNumber': 'xyz',
  'resumeName': 'https://drive.google.com/file/d/abcd/view',
};
const draft = {
  'handle': 'ada-test',
  'readme': '# Hello\n{{codeforces}}\n{{skills}}\n{{skills}}',
  'visibility': {
    'readme': 'public',
    'leetcode': 'companies',
    'codeforces': 'private',
    'skills': 'public',
    'projects': 'public',
  },
  'audience': 'public',
  'leetcode': 'ada_123',
  'codeforces': 'secret',
  'theme': 'orbit',
};

void main() {
  testWidgets('A shared link loads only its filtered page at startup', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = '/@ada-test';
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);
    // Supabase creates a JSON worker isolate outside Flutter's fake clock.
    final client = (await tester.runAsync(
      () async => SupabaseClient(
        'https://example.test',
        'test',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/rest/v1/rpc/read_portfolio');
          expect(request.body, contains('ada-test'));
          return http.Response(
            '{"name":"Ada","college":"IIT Indore","theme":"orbit","handle":"ada-test","fields":{"skills":["Dart"]}}',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    ))!;
    addTearDown(client.dispose);
    await tester.pumpWidget(UniloopApp(client: client));
    await tester.pumpAndSettle();
    expect(find.byType(SharedPortfolioPage), findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    expect(find.byTooltip('UniLoop home'), findsOneWidget);
  });

  test('Draft starts hidden and previews include only allowed fields', () {
    final empty = PortfolioDraft.from({});
    expect(empty.preview(student, company: false), isNull);
    expect(empty.preview(student, company: true)!['fields'], isEmpty);
    final model = PortfolioDraft.from(draft);
    final fields = model.preview(student, company: false)!['fields'] as Map;
    expect(fields.keys, unorderedEquals(['readme', 'skills', 'projects']));
    expect(
      fields['projects'].single.keys,
      unorderedEquals(['title', 'desc', 'tech']),
    );
    final company = model.preview(student, company: true)!['fields'] as Map;
    expect(company, {...fields, 'leetcode': 'ada_123'});
    model.audience = Audience.companies;
    expect(model.preview(student, company: false), isNull);
  });

  test('Routes and links accept only supported paths and hosts', () {
    expect(profileRoute('/@ada-test'), 'ada-test');
    for (final bad in ['/', '/student', '/@ab', '/@ada/other', '/@Ada']) {
      expect(profileRoute(bad), isNull);
    }
    expect(
      codingHandle('leetcode', 'https://leetcode.com/u/ada_123/'),
      'ada_123',
    );
    expect(
      codingHandle('codeforces', 'https://codeforces.com/profile/ada.1'),
      'ada.1',
    );
    expect(
      portfolioLink('codeforces', 'ada.1').toString(),
      'https://codeforces.com/profile/ada.1',
    );
    for (final bad in [
      '..',
      'a/b',
      'https://codeforces.com.evil.test/profile/ada',
      'https://leetcode.com/u/ada',
      'javascript:alert(1)',
    ]) {
      expect(portfolioLink('codeforces', bad), isNull);
    }
    expect(portfolioLink('resume', 'https://evil.test/file/d/abc'), isNull);
  });

  for (final width in [320.0, 1200.0]) {
    testWidgets('Editing and publishing at width $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 840);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final actions = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: PortfolioEditor(
            student: student,
            initial: const {'draft': draft, 'revision': 1},
            save: (value, action, revision) async {
              actions.add('$action-$revision');
              return revision + 1;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Private draft'), findsOneWidget);
      final preview = find.byType(PortfolioView);
      expect(
        find.descendant(of: preview, matching: find.text('Dart')),
        findsOneWidget,
      );
      expect(find.text('@ada_123'), findsOneWidget);
      expect(find.text('@secret'), findsNothing);
      await tester.ensureVisible(find.text('Public'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Public'));
      await tester.pumpAndSettle();
      expect(find.text('@ada_123'), findsNothing);
      await tester.ensureVisible(find.byType(TextFormField).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'NEW-NAME');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(actions, ['draft-1']);
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();
      expect(find.text('Publish @new-name?'), findsOneWidget);
      expect(actions, ['draft-1']);
      await tester.tap(find.text('Publish now'));
      await tester.pumpAndSettle();
      expect(actions, ['draft-1', 'publish-2']);
      await tester.ensureVisible(find.text('Unpublish'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unpublish'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unpublish').last);
      await tester.pumpAndSettle();
      expect(actions.last, 'unpublish-3');
      expect(find.text('Private draft'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
