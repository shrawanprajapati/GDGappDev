import { createRequire } from 'node:module';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
const { PGlite } = createRequire(new URL('../../.dart_tool/sql-check/package.json', import.meta.url))('@electric-sql/pglite');
const db = new PGlite();
try {
  await db.exec(`create role authenticated; create schema auth; create schema storage;
    create function auth.uid() returns uuid language sql as $$ select current_setting('test.uid')::uuid $$;
    create table storage.buckets(id text primary key,name text,public boolean,file_size_limit bigint,allowed_mime_types text[]);
    create table storage.objects(bucket_id text,name text);
    alter table storage.objects enable row level security;
    grant usage on schema auth,storage to authenticated;
    grant all on storage.objects to authenticated;`);
  await db.exec(readFileSync(new URL('../migrations/20261213145953_student_files.sql',import.meta.url),'utf8'));
  await db.exec(`set role authenticated; set test.uid='00000000-0000-0000-0000-000000000001';
    insert into storage.objects values ('student-photos',auth.uid()||'/avatar.png'),('student-resumes',auth.uid()||'/resume.pdf');`);
  assert.equal((await db.query('select * from storage.objects')).rows.length,2);
  await db.exec("set test.uid='00000000-0000-0000-0000-000000000002'");
  assert.equal((await db.query('select * from storage.objects')).rows.length,0);
  assert.equal((await db.query('delete from storage.objects returning name')).rows.length,0);
  await assert.rejects(db.exec("insert into storage.objects values ('student-resumes','00000000-0000-0000-0000-000000000001/resume.pdf')"),{code:'42501'});
  console.log('Student file isolation passed');
} finally { await db.close(); }
