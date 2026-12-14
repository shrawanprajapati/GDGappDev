import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/core/data/mock_store.dart';
import 'package:uniloop/core/data/student_profile.dart';
import 'package:uniloop/student/profile/profile_page.dart';

void main() {
  const access = {
    'slug': 'iiti',
    'college_id': 'college-id',
    'college_name': 'IIT Indore',
    'verification_method': 'campus_email',
    'branch': 'Civil Engineering',
    'roll_number': '250004099',
    'batch': '2025',
  };
  test('Only an approved campus opens its own dashboard', () {
    expect(campusDetails([], 'iiti'), isNull);
    expect(campusDetails([access], 'elsewhere'), isNull);
    expect(
      campusDetails([
        {...access, 'verification_method': 'pending'},
      ], 'iiti'),
      isNull,
    );
    final manual = campusDetails([
      {...access, 'verification_method': 'manual', 'roll_number': null},
    ], 'iiti');
    expect(manual?['collegeName'], 'IIT Indore');
    expect(manual?.containsKey('branch'), isFalse);
    expect(
      profileChanges({
        'branch': 'anything',
        'role': 'admin',
        'skills': [],
        'resumeName': 'cv.pdf',
      }),
      {'skills': [], 'resume_reference': 'cv.pdf'},
    );
  });

  testWidgets(
    'Loaded profile supports retry and saves only after confirmation',
    (tester) async {
      var fail = true;
      Map<String, dynamic>? saved;
      MockStore.beginStudentSession(
        'abc',
        'Ada',
        'ce250004099@iiti.ac.in',
        details: {
          ...campusDetails([access], 'iiti')!,
          'skills': ['Flutter'],
        },
        persist: (data) async {
          if (fail) throw StateError('offline');
          saved = profileChanges(data);
        },
      );
      addTearDown(() => MockStore.endStudentSession('abc'));
      await tester.pumpWidget(MaterialApp(home: ProfilePage()));
      expect(find.text('Civil Engineering'), findsOneWidget);
      expect(find.text('IIT Indore · Email verified'), findsOneWidget);
      expect(find.textContaining('Batch 2025'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Ada Test');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(MockStore.instance.currentUser?['name'], 'Ada');
      expect(find.text('Edit Profile'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(saved?['display_name'], 'Ada Test');
      expect(saved?['skills'], ['Flutter']);
      expect(find.text('Ada Test'), findsOneWidget);
    },
  );
}
