import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/core/data/student_files.dart';

void main() {
  test('Check the PDF header and end marker before upload', () {
    Uint8List bytes(String value) => Uint8List.fromList(ascii.encode(value));
    expect(validPdf(bytes('%PDF-1.7\ncontent\n%%EOF\n')), isTrue);
    expect(validPdf(bytes('%PDF-1.7\ntruncated')), isFalse);
    expect(validPdf(bytes('unrelated text %%EOF')), isFalse);
    expect(validPdf(Uint8List(0)), isFalse);
  });

  test('Only Google-hosted pictures from the Google identity are used', () {
    User user(String url) => User.fromJson({
      'id': 'test', 'aud': 'authenticated','created_at':'2026-01-01',
      'identities': [{
        'id':'google-id','identity_id':'123','user_id':'test','provider':'google',
        'identity_data': {'picture':url},
      }],
    })!;
    const url = 'https://lh3.googleusercontent.com/a/test';
    expect(googlePhoto(user(url)), url);
    expect(googlePhoto(user('https://lh3.googleusercontent.com.example.org/test')), isNull);
  });
}
