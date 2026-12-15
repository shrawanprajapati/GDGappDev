import 'package:flutter/material.dart';
import 'package:uniloop/core/data/student_profile.dart';
import 'package:uniloop/student/profile/resume_link.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/core/data/student_files.dart';

void main() {
  const drive = 'https://drive.google.com/file/d/abc_123-xy/view?usp=sharing';
  const docs = 'https://docs.google.com/document/d/abc/edit?usp=sharing';
  test('Resume accepts only HTTPS Drive file and Docs share links', () {
    for (final url in [
      drive,
      docs,
      'https://drive.google.com/open?id=abc-123',
      'https://drive.google.com/file/u/0/d/abc/view',
    ]) {
      expect(resumeLink(' $url ').toString(), url);
    }
    for (final url in [
      '',
      'resume.pdf',
      'https://drive.google.com.evil.org/file/d/test',
      'https://drive.google.com@other.com/file/d/a',
      'http://drive.google.com/file/d/test',
      'https://drive.google.com/drive/folders/testing',
      'https://drive.google.com/open?foo=123',
      'https://docs.google.com/document/d/',
      'https://other.com',
      'https://drive.google.com:8080/file/d/x',
      'https://drive.google.com/file/d/${'a' * 2100}',
    ]) {
      expect(resumeLink(url), isNull, reason: url);
    }
  });

  testWidgets('Resume link validates, retries and persists edits and removal', (
    tester,
  ) async {
    String saved = '';
    bool fail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, refresh) => ResumeLink(
              reference: saved,
              onSave: (value) async {
                if (fail) throw StateError('offline');
                refresh(
                  () => saved = profileChanges({
                    'resumeName': value,
                  })['resume_reference'],
                );
              },
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Add Drive link');
    await tester.enterText(find.byType(TextField), 'https://evil.test');
    await tap('Save link');
    expect(find.textContaining('Paste a Google Drive'), findsOneWidget);
    await tester.enterText(find.byType(TextField), drive);
    await tap('Save link');
    expect(saved, isEmpty);
    expect(find.textContaining('Could not save'), findsOneWidget);
    fail = false;
    await tap('Save link');
    expect(saved, drive);
    expect(find.text('Open resume'), findsOneWidget);
    await tap('Edit link');
    await tester.enterText(find.byType(TextField), docs);
    await tap('Save link');
    expect(saved, docs);
    await tap('Remove link');
    expect(saved, isEmpty);
    expect(find.text('Add Drive link'), findsOneWidget);
  });

  test('Only Google-hosted pictures from the Google identity are used', () {
    User user(String url) => User.fromJson({
      'id': 'test',
      'aud': 'authenticated',
      'created_at': '2026-01-01',
      'identities': [
        {
          'id': 'google-id',
          'identity_id': '123',
          'user_id': 'test',
          'provider': 'google',
          'identity_data': {'picture': url},
        },
      ],
    })!;
    const url = 'https://lh3.googleusercontent.com/a/test';
    expect(googlePhoto(user(url)), url);
    expect(
      googlePhoto(user('https://lh3.googleusercontent.com.example.org/test')),
      isNull,
    );
  });
}
