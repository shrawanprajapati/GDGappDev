import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniloop/auth/campus_access.dart';

void main() {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  test('Visitor can discover IIT Indore without private table access', () async {
    expect(validConfig(url, key), isTrue);
    final client = SupabaseClient(url, key);
    addTearDown(client.dispose);
    final college = await client
        .from('colleges')
        .select('name')
        .eq('slug', 'iiti')
        .single();
    expect(college['name'], 'IIT Indore');
    for (final table in ['profiles', 'college_memberships']) {
      await expectLater(
        client.from(table).select().limit(0),
        throwsA(isA<PostgrestException>().having((e) => e.code, 'code', '42501')),
      );
    }
  }, skip: url.isEmpty && key.isEmpty);
}
