-- Manual decisions remain in college_memberships. Compute email access from
-- current Auth records so a revoked identity never leaves a permanent grant.
create table uniloop_private.student_email_rules (
  domain text not null check (domain = lower(domain) and domain ~ '^[a-z0-9.-]+$'),
  prefix text not null check (prefix ~ '^[a-z]*$'),
  college_id uuid not null references public.colleges on delete cascade,
  branch text not null check (length(trim(branch)) > 0),
  roll_digits smallint not null check (roll_digits between 2 and 32),
  year_position smallint not null check (year_position >= 1),
  year_digits smallint not null check (year_digits in (2,4)),
  check (year_position + year_digits - 1 <= roll_digits),
  enabled boolean not null default true,
  primary key (domain, prefix)
);
create index student_rules_by_college on uniloop_private.student_email_rules(college_id);
alter table uniloop_private.student_email_rules enable row level security;
revoke all on uniloop_private.student_email_rules from public, anon, authenticated;

insert into uniloop_private.student_email_rules
  (college_id, domain, prefix, branch, roll_digits, year_position, year_digits)
select (select id from public.colleges where slug='iiti'), 'iiti.ac.in', prefix, branch, 9, 1, 2
from (values
  ('ce','Civil Engineering'),
  ('cse','Computer Science and Engineering'),
  ('che','Chemical Engineering'),
  ('mc','Mathematics and Computing'),
  ('ee','Electrical Engineering'),
  ('me','Mechanical Engineering'),
  ('mems','Metallurgical Engineering and Materials Science'),
  ('sse','Space Sciences and Engineering'),
  ('ep','Engineering Physics'),
  ('bdes','Design')
) as branches(prefix, branch);

-- No arguments: callers cannot supply another user, email, role or college.
create function uniloop_private.student_access()
returns table (college_id uuid, slug text, college_name text, verification_method text,
               branch text, roll_number text, batch text)
language sql stable security definer set search_path = '' as $$
  with account as (
    select u.id, lower(u.email) as email, u.email_confirmed_at
    from auth.users u
    where u.id = (select auth.uid()) and u.deleted_at is null
      and (u.banned_until is null or u.banned_until <= now())
      and not coalesce(u.is_anonymous, false)
  ), matched as (
    select r.college_id, r.branch, parts[2] as roll_number,
           case when r.year_digits=2 then '20' else '' end ||
             substr(parts[2], r.year_position, r.year_digits) as batch
    from account a
    cross join lateral regexp_match(a.email, '^([a-z]*)([0-9]+)@([a-z0-9.-]+)$') as parts
    join uniloop_private.student_email_rules r
      on r.domain=parts[3] and r.prefix=parts[1] and r.roll_digits=length(parts[2])
    where r.enabled and a.email_confirmed_at is not null and exists (
      select 1 from auth.identities i
      where i.user_id=a.id and lower(i.identity_data->>'email')=a.email
        and (i.provider='email' or
             (i.provider='google' and i.identity_data->'email_verified'='true'::jsonb))
    )
  ), approvals as (
    select m.college_id, m.status from public.college_memberships m
    join account a on m.user_id=a.id where m.role='student'
  )
  select c.id, c.slug, c.name,
         case when m.status='verified' then 'manual' else 'campus_email' end,
         e.branch, e.roll_number, e.batch
  from matched e full join approvals m on m.college_id=e.college_id
  join public.colleges c on c.id=coalesce(e.college_id,m.college_id)
  where c.published and m.status is distinct from 'rejected'
    and (m.status='verified' or e.college_id is not null)
  order by e.college_id is null, c.slug;
$$;

revoke all on function uniloop_private.student_access() from public, anon, authenticated;
revoke all on function uniloop_private.bump_club_revision() from public, anon, authenticated;
grant usage on schema uniloop_private to authenticated;
grant execute on function uniloop_private.student_access() to authenticated;

create function public.my_student_access()
returns table (college_id uuid, slug text, college_name text, verification_method text,
               branch text, roll_number text, batch text)
language sql stable security invoker set search_path = '' as $$
  select * from uniloop_private.student_access();
$$;
revoke all on function public.my_student_access() from public, anon, authenticated;
grant execute on function public.my_student_access() to authenticated;

-- Ownership checks still apply. Public club browsing and separate admin grants
-- do not depend on student status.
alter policy edit_own_name on public.profiles
  using (id=(select auth.uid()) and exists (select 1 from uniloop_private.student_access()))
  with check (id=(select auth.uid()) and exists (select 1 from uniloop_private.student_access()));

create policy require_student_for_files on storage.objects as restrictive for all to authenticated
  using (bucket_id not in ('student-photos','student-resumes')
         or exists (select 1 from uniloop_private.student_access()))
  with check (bucket_id not in ('student-photos','student-resumes')
              or exists (select 1 from uniloop_private.student_access()));
