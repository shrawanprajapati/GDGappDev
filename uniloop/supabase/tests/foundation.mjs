// From the Flutter root: npm install --prefix .dart_tool/sql-check --no-save --ignore-scripts @electric-sql/pglite
// node supabase/tests/foundation.mjs
import { createRequire } from 'node:module';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
const { PGlite } = createRequire(new URL('../../.dart_tool/sql-check/package.json', import.meta.url))('@electric-sql/pglite');
const db = new PGlite();
const first = '00000000-0000-0000-0000-000000000001';
const other = '00000000-0000-0000-0000-000000000002';
const count = async table => (await db.query(`select count(*)::int as n from public.${table}`)).rows[0].n;
const denied = sql => assert.rejects(db.exec(sql), {code:'42501'});
try {
  await db.exec(`create role anon; create role authenticated; create schema auth;
    create table auth.users(id uuid primary key, raw_user_meta_data jsonb);
    create function auth.uid() returns uuid language sql as $$ select current_setting('test.uid')::uuid $$;
    grant usage on schema auth to authenticated;
    insert into auth.users values ('${other}',null);`);
  for (const file of ['20261213132622_foundation.sql','20261213132712_restrict_rls_helper.sql','20261213145506_profile_details.sql']) {
    await db.exec(readFileSync(new URL('../migrations/'+file, import.meta.url),'utf8'));
  }
  await db.exec(`insert into auth.users values ('${first}','{"role":"admin","full_name":"Ada"}');
    insert into colleges(slug,name) values ('hidden','Hidden');
    set role anon;`);
  assert.equal(await count('colleges'),1);
  await denied('select * from profiles');
  await denied('select * from college_memberships');
  await db.exec(`set role authenticated; set test.uid = '${first}';`);
  assert.equal(await count('profiles'),1);
  const saved = await db.query(`update profiles set bio='Student', skills=array['Dart'],
    projects='[{"title":"App"}]', resume_reference='cv.pdf' returning bio,skills,projects,resume_reference`);
  assert.deepEqual(saved.rows,[{bio:'Student',skills:['Dart'],projects:[{title:'App'}],resume_reference:'cv.pdf'}]);
  await denied('update profiles set id = gen_random_uuid()');
  assert.equal((await db.query("update profiles set bio='X' where id=$1 returning id",[other])).rows.length,0);
  await db.exec("update profiles set skills='{}', projects='[]', bio=''");
  assert.deepEqual((await db.query('select skills,projects,bio from profiles')).rows,[{skills:[],projects:[],bio:''}]);
  assert.equal((await db.query('select display_name from profiles')).rows[0].display_name,'Ada');
  assert.equal(await count('college_memberships'),0);
  const insert = 'insert into college_memberships(user_id,college_id)';
  await denied(`${insert} select '${other}',id from colleges`);
  await denied(`insert into college_memberships(user_id,college_id,role) select '${first}',id,'admin' from colleges`);
  await db.exec(`${insert} select '${first}',id from colleges`);
  assert.deepEqual((await db.query('select role,status from college_memberships')).rows,[{role:'student',status:'pending'}]);
  await denied("update college_memberships set status = 'verified'");
  await db.exec(`set test.uid = '${other}';`);
  assert.equal(await count('college_memberships'),0);
  assert.equal((await db.query("update profiles set display_name='X' where id=$1 returning id",[first])).rows.length,0);
  console.log('Foundation permission checks passed');
  await db.exec('reset role; create publication supabase_realtime');
  await db.exec(readFileSync(new URL('../migrations/20261213172133_clubs.sql',import.meta.url),'utf8'));
  await db.exec(`insert into club_admins values ('iiti-gdg','${first}');
    insert into clubs(id,council_id,name,description) values ('other','iiti-technical','Other','Separate club');
    set role anon`);
  assert.equal(await count('clubs'),2);
  await denied('select * from club_admins');
  await denied("update clubs set name='Bad'");
  await db.exec('set role authenticated');
  assert.equal(await count('club_admins'),0);
  await denied(`insert into club_admins values ('iiti-gdg','${other}')`);
  assert.equal((await db.query("update clubs set name='Bad' returning id")).rows.length,0);
  await db.exec(`set test.uid='${first}'`);
  await denied("update clubs set council_id='other'");
  assert.deepEqual((await db.query("update clubs set description='Updated', events='[{\"title\":\"Talk\"}]' returning id,revision")).rows,[{id:'iiti-gdg',revision:2}]);
  assert.equal((await db.query("update clubs set name='Stale' where revision=1 returning id")).rows.length,0);
  await db.exec(`set test.uid='${other}'`);
  assert.deepEqual((await db.query("select description,events from clubs where id='iiti-gdg'")).rows,[{description:'Updated',events:[{title:'Talk'}]}]);
  console.log('GDG admin and student checks passed');
  await db.exec(`reset role;
    alter table auth.users add column email text, add column email_confirmed_at timestamptz,
      add column banned_until timestamptz, add column deleted_at timestamptz, add column is_anonymous boolean;
    create table auth.identities(user_id uuid, provider text, identity_data jsonb);
    create schema storage;
    create table storage.buckets(id text, name text, public boolean, file_size_limit bigint, allowed_mime_types text[]);
    create table storage.objects(bucket_id text,name text);
    alter table storage.objects enable row level security;
    grant usage on schema storage to authenticated;
    grant select, insert, update, delete on storage.objects to authenticated;`);
  for (const file of ['20261213145953_student_files.sql','20261213204025_student_verification.sql']) {
    await db.exec(readFileSync(new URL('../migrations/'+file,import.meta.url),'utf8'));
  }
  const access = async () => (await db.query('select slug,verification_method,branch,roll_number,batch from my_student_access()')).rows;
  const admin = async sql => db.exec('reset role;'+sql+';set role authenticated');
  const email = async value => admin(`update auth.users set email='${value}' where id='${first}';
    update auth.identities set identity_data=jsonb_build_object('email','${value}','email_verified',true)`);
  const upload = `insert into storage.objects values('student-resumes','${first}/resume.pdf')`;
  await db.exec('set role anon');
  await denied('select * from my_student_access()');
  await db.exec(`set role authenticated;set test.uid='${first}'`);
  await denied('select * from uniloop_private.student_email_rules');
  await denied(upload);
  assert.equal((await db.query("update profiles set bio='X' returning id")).rows.length,0);
  await admin(`insert into auth.identities values ('${first}','google','{}')`);
  await email('CE250004099@iiti.ac.in');
  assert.deepEqual(await access(),[]);
  await admin("update auth.users set email_confirmed_at=now()");
  assert.deepEqual(await access(),[{slug:'iiti',verification_method:'campus_email',branch:'Civil Engineering',roll_number:'250004099',batch:'2025'}]);
  await db.exec(upload);
  await denied(`insert into storage.objects values('student-resumes','${other}/resume.pdf')`);
  assert.equal((await db.query("update profiles set bio='Verified' returning id")).rows.length,1);
  await admin("update auth.identities set identity_data=identity_data || '{\"email_verified\":false}'");
  assert.deepEqual(await access(),[]);
  await admin("update auth.identities set provider='email'");
  assert.equal((await access()).length,1);
  await admin("update auth.users set email='cse240001234@iiti.ac.in'");
  assert.deepEqual(await access(),[]);
  assert.equal((await db.query('select * from storage.objects')).rows.length,0);
  for (const invalid of ['ce250004099@iiti.ac.in.test','ce250004099@gmail.com','xyz250004099@iiti.ac.in','ce25000409@iiti.ac.in','staff@iiti.ac.in','ce250004099+tag@iiti.ac.in']) {
    await email(invalid);
    assert.deepEqual(await access(),[]);
  }
  await admin("update college_memberships set status='verified'");
  assert.equal((await access())[0].verification_method,'manual');
  await email('cse240001234@iiti.ac.in');
  await admin("update college_memberships set status='rejected'");
  assert.deepEqual(await access(),[]);
  await admin(`insert into uniloop_private.student_email_rules
    select 'example.edu','cs',id,'Computing',8,3,4,true from colleges where slug='hidden'`);
  await email('cs00202410@example.edu');
  assert.deepEqual(await access(),[]);
  await admin("update colleges set published=true where slug='hidden'");
  assert.deepEqual(await access(),[{slug:'hidden',verification_method:'campus_email',branch:'Computing',roll_number:'00202410',batch:'2024'}]);
  await admin("update uniloop_private.student_email_rules set enabled=false");
  assert.deepEqual(await access(),[]);
  console.log('Student verification, revocation and file policies passed');
} finally { await db.close(); }
