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
  await db.exec('reset role');
  await db.exec(readFileSync(new URL('../migrations/20261214193117_campus_club_themes.sql',import.meta.url),'utf8'));
  await db.exec(`insert into council_admins values ('iiti-cultural','${other}');
    insert into club_admins values ('iiti-music','${other}');
    set role anon`);
  assert.equal(await count('councils'),4);
  assert.equal(await count('clubs'),13); // Includes the extra test club.
  assert.equal(await count('club_themes'),12);
  await denied('select * from council_admins');
  await denied("update councils set name='X'");
  await db.exec(`set role authenticated; set test.uid='${first}'`);
  assert.equal(await count('council_admins'),0);
  await denied("update club_themes set is_free=false");
  await denied(`insert into council_admins values ('iiti-sports','${first}')`);
  assert.equal((await db.query("update councils set theme_id='orbit' returning id")).rows.length,0);
  assert.equal((await db.query("select description from clubs where id='iiti-gdg'")).rows[0].description,'Updated');
  assert.deepEqual((await db.query("update clubs set theme_id='orbit' returning id")).rows,[{id:'iiti-gdg'}]);
  await db.exec(`set test.uid='${other}'`);
  await denied('update councils set revision=2');
  await denied('update councils set college_id=gen_random_uuid()');
  assert.deepEqual((await db.query("update councils set theme_id='motion' where revision=1 returning id,revision")).rows,[{id:'iiti-cultural',revision:2}]);
  assert.equal((await db.query("update councils set name='Stale' where revision=1 returning id")).rows.length,0);
  assert.deepEqual((await db.query("update clubs set theme_id='stage' returning id")).rows,[{id:'iiti-music'}]);
  await admin("update club_themes set is_free=false where id='bloom'");
  await denied("update clubs set theme_id='bloom'");
  await denied("update councils set theme_id='bloom'");
  console.log('Council and club theme permissions passed');
  for(const [table,id] of [['clubs','iiti-music'],['councils','iiti-cultural']]) {
    const events = [{id:'example',title:'Open mic',date:'2099-12-19',time:'18:00',venue:'Hall'}];
    await db.exec(`set test.uid='${other}'`);
    assert.deepEqual((await db.query(`update ${table} set events=$1 returning id`,[JSON.stringify(events)])).rows,[{id}]);
    await db.exec(`set test.uid='${first}'`);
    assert.deepEqual((await db.query(`select events from ${table} where id=$1`,[id])).rows,[{events}]);
    assert.equal((await db.query(`update ${table} set events='[]' where id=$1 returning id`,[id])).rows.length,0);
  }
  console.log('Club and council events visible to students and editable only by the assigned admin');
  await admin(readFileSync(new URL('../migrations/20261214210337_resume_drive_links.sql',import.meta.url),'utf8'));
  await db.exec(`set test.uid='${first}'`);
  await email('ce250004099@iiti.ac.in');
  await admin("update college_memberships set status='verified'");
  assert.equal((await db.query("select * from storage.objects where bucket_id='student-resumes'")).rows.length,1);
  await denied(upload);
  await denied("update storage.objects set name=name where bucket_id='student-resumes'");
  await db.exec(`insert into storage.objects values('student-photos','${first}/avatar.png')`);
  for(const link of ['https://drive.google.com/file/d/abC-12_/view?usp=sharing','https://docs.google.com/document/d/abc/edit','https://drive.google.com/open?id=example','']) {
    assert.deepEqual((await db.query('update profiles set resume_reference=$1 returning resume_reference',[link])).rows,[{resume_reference:link}]);
  }
  for (const bad of ['resume.pdf','http://drive.google.com/file/d/test','https://drive.google.com.evil.test/file/d/test','https://drive.google.com/drive/folders/test']) {
    await assert.rejects(db.query('update profiles set resume_reference=$1',[bad]),{code:'23514'});
  }
  console.log('Drive links, private legacy reads, blocked PDF writes and avatar uploads passed');
  await admin(readFileSync(new URL('../migrations/20261215084252_student_portfolios.sql',import.meta.url),'utf8'));
  const settings = {handle:'ada-test',audience:'public',theme:'orbit',readme:'# Hello',
    leetcode:'ada123',codeforces:'ada-01',visibility:{readme:'public',leetcode:'companies',codeforces:'private',skills:'public'}};
  const save = async (draft,action,rev) => (await db.query(
    "select public.save_portfolio(id,$1,$2,$3) as rev from public.colleges where slug='iiti'",
    [JSON.stringify(draft),action,rev])).rows[0].rev;
  const read = async () => (await db.query("select public.read_portfolio('ada-test') as profile")).rows[0].profile;
  await db.exec("update profiles set skills=array['Dart']");
  assert.equal(await save(settings,'draft',0),1);
  assert.equal(await read(),null);
  assert.equal(await save(settings,'publish',1),2);
  assert.equal(await save({...settings,readme:'draft only'},'draft',2),3);
  await assert.rejects(save(settings,'publish',2),{code:'40001'});
  await denied("update student_portfolios set snapshot='{}'");
  await denied("select snapshot from student_portfolios");
  await db.exec(`set test.uid='${other}'`);
  assert.equal((await db.query('select draft from student_portfolios')).rows.length,0);
  await denied("insert into portfolio_private.recruiters default values");
  await assert.rejects(save(settings,'publish',0),{code:'42501'});
  const publicView = await read();
  assert.deepEqual(publicView.fields,{readme:'# Hello',skills:['Dart']});
  assert.deepEqual(Object.keys(publicView).sort(),['college','fields','handle','name','theme']);
  await db.exec('set role anon');
  await denied('select draft from student_portfolios');
  assert.deepEqual(await read(),publicView);
  await db.exec('set role authenticated');
  await admin(`update auth.users set email='hr@example.org',email_confirmed_at=now() where id='${other}';
    insert into portfolio_private.recruiters values ('${other}','Example','hr@example.org',now()+interval '1 hour')`);
  assert.deepEqual((await read()).fields,{...publicView.fields,leetcode:'ada123'});
  await db.exec(`set test.uid='${first}'`);
  assert.equal(await save({...settings,audience:'companies'},'publish',3),4);
  assert.equal(await read(),null);
  await db.exec(`set test.uid='${other}'`);
  assert.equal((await read()).fields.leetcode,'ada123');
  await admin("update auth.users set email='new@example.org' where email='hr@example.org'");
  assert.equal(await read(),null);
  await admin("update auth.users set email='hr@example.org' where email='new@example.org'; update portfolio_private.recruiters set valid_until=now()");
  assert.equal(await read(),null);
  await db.exec(`set test.uid='${first}'`);
  assert.equal(await save(settings,'unpublish',4),5);
  await admin("update portfolio_private.recruiters set valid_until=now()+interval '1 hour'");
  await db.exec(`set test.uid='${other}'`);
  assert.equal(await read(),null);
  console.log('Portfolio drafts, audience isolation, approved and expired recruiters and unpublishing passed');
} finally { await db.close(); }
