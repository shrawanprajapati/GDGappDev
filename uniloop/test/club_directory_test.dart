import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniloop/student/council_clubs_page.dart';

void main() {
  testWidgets('offline directory opens a council, club list and themed page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CampusCouncils(
            client: null,
            collegeId: null,
            campus: 'IIT Indore',
          ),
        ),
      ),
    );

    expect(find.text('Science and Technology Council'), findsOneWidget);
    await tester.tap(find.text('Science and Technology Council'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Clubs & teams'), findsOneWidget);
    final programmingClub = find.text('The Programming Club');
    expect(programmingClub, findsOneWidget);
    await tester.ensureVisible(programmingClub);
    await tester.tap(programmingClub);
    await tester.pumpAndSettle();

    expect(find.text('The Programming Club'), findsWidgets);
    expect(find.text('IIT Indore'), findsWidgets);
  });
}
