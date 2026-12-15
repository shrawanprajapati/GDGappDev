-- Private drafts, immutable-at-publish profile snapshots and a narrow reader.
-- Existing profiles and their owner-only policies are unchanged.
create schema portfolio_private;
revoke all on schema portfolio_private from public, anon, authenticated;
grant usage on schema portfolio_private to anon, authenticated;

create table portfolio_private.recruiters (
  user_id uuid primary key references auth.users on delete cascade,
  company_name text not null check (length(trim(company_name)) between 1 and 160),
  verified_email text not null,
  valid_until timestamptz not null
);
alter table portfolio_private.recruiters enable row level security;
revoke all on portfolio_private.recruiters from public, anon, authenticated;
create policy deny_client_approvals on portfolio_private.recruiters as restrictive
  for all to anon, authenticated using(false) with check(false);

create table public.student_portfolios (
  user_id uuid primary key references public.profiles on delete cascade,
  college_id uuid not null references public.colleges,
  draft jsonb not null,
  revision integer not null default 1,
  live_handle text unique,
  snapshot jsonb,
  check ((live_handle is null) = (snapshot is null))
);
create index portfolio_campus_idx on public.student_portfolios(college_id);
alter table public.student_portfolios enable row level security;
revoke all on public.student_portfolios from public, anon, authenticated;
grant select(user_id,college_id,draft,revision,live_handle) on public.student_portfolios to authenticated;
create policy read_my_portfolio on public.student_portfolios for select to authenticated
  using (user_id = (select auth.uid()));

create function portfolio_private.save_portfolio(p_college uuid,p_draft jsonb,p_action text,p_revision integer)
returns integer language plpgsql security definer set search_path='' as $$
declare
  uid uuid := auth.uid();
  campus record;
  profile public.profiles;
  handle text := p_draft->>'handle';
  fields jsonb;
  live jsonb;
  rev integer;
  field text;
begin
  if uid is null then raise insufficient_privilege; end if;
  if p_action='unpublish' then
    update public.student_portfolios set snapshot=null,live_handle=null,revision=revision+1
      where user_id=uid and revision=p_revision returning revision into rev;
    if not found then raise serialization_failure; end if;
    return rev;
  end if;
  select * into campus from uniloop_private.student_access() where college_id=p_college;
  if not found then raise insufficient_privilege; end if;
  if p_action is null or p_action not in ('draft','publish') or p_revision is null or p_revision < 0
    or jsonb_typeof(p_draft) is distinct from 'object' or octet_length(p_draft::text)>24000
    or coalesce(p_draft->>'audience','') not in ('public','companies')
    or coalesce(p_draft->>'theme','') not in ('orbit','terminal','bloom','stage')
    or jsonb_typeof(p_draft->'visibility') is distinct from 'object'
    or jsonb_typeof(p_draft->'handle') is distinct from 'string'
    or (handle <> '' and handle !~ '^[a-z0-9][a-z0-9_-]{2,29}$')
    or jsonb_typeof(p_draft->'leetcode') is distinct from 'string'
    or jsonb_typeof(p_draft->'codeforces') is distinct from 'string'
    or jsonb_typeof(p_draft->'readme') is distinct from 'string'
    or length(p_draft->>'readme')>4000
    or coalesce(p_draft->>'leetcode','') !~ '^[A-Za-z0-9_-]{0,40}$'
    or coalesce(p_draft->>'codeforces','') !~ '^[A-Za-z0-9_.-]{0,40}$'
    or p_draft->>'codeforces' in ('.','..')
    or (p_action='publish' and handle='')
    then raise check_violation using message='Invalid portfolio'; end if;

  if p_action='publish' then
    select * into strict profile from public.profiles where id=uid;
    fields := jsonb_build_object('readme',p_draft->>'readme','skills',profile.skills,
      'projects',(select coalesce(jsonb_agg(jsonb_build_object('title',pr->>'title',
      'desc',pr->>'desc','tech',pr->>'tech')),'[]'::jsonb) from jsonb_array_elements(profile.projects) pr),
      'achievements',profile.achievements,'clubs',profile.clubs,'branch',campus.branch,
      'batch',campus.batch,'resume',profile.resume_reference,'leetcode',p_draft->>'leetcode',
      'codeforces',p_draft->>'codeforces','github',profile.github,'linkedin',profile.linkedin);
    live := jsonb_build_object('name',profile.display_name,'theme',p_draft->>'theme',
      'audience',p_draft->>'audience','public','{}'::jsonb,'companies','{}'::jsonb);
    for field in select jsonb_object_keys(fields) loop
      if p_draft->'visibility'->>field in ('public','companies') then
        live := jsonb_set(live,array[p_draft->'visibility'->>field,field],fields->field);
      end if;
    end loop;
  else
    handle := null;
  end if;

  if p_revision=0 then
    insert into public.student_portfolios(user_id,college_id,draft,live_handle,snapshot)
      values(uid,p_college,p_draft,handle,live) returning revision into rev;
  else
    update public.student_portfolios set draft=p_draft,revision=revision+1,
      college_id=case when p_action='publish' then p_college else college_id end,
      live_handle=case when p_action='publish' then handle else live_handle end,
      snapshot=case when p_action='publish' then live else snapshot end
      where user_id=uid and revision=p_revision returning revision into rev;
    if not found then raise serialization_failure; end if;
  end if;
  return rev;
end $$;

create function public.save_portfolio(p_college uuid,p_draft jsonb,p_action text,p_revision integer)
returns integer language sql security invoker set search_path='' as $$
  select portfolio_private.save_portfolio(p_college,p_draft,p_action,p_revision);
$$;
revoke all on function portfolio_private.save_portfolio(uuid,jsonb,text,integer),
  public.save_portfolio(uuid,jsonb,text,integer) from public,anon,authenticated;
grant execute on function portfolio_private.save_portfolio(uuid,jsonb,text,integer),
  public.save_portfolio(uuid,jsonb,text,integer) to authenticated;

-- Only the authenticated account, its current confirmed email and a trusted
-- time-limited approval can unlock the additional fields. No caller role input.
create function portfolio_private.read_portfolio(p_handle text)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare
  recruiter boolean;
  result jsonb;
begin
  select exists (
    select from portfolio_private.recruiters r join auth.users u on u.id=r.user_id
    where r.user_id=auth.uid() and r.valid_until>now() and lower(u.email)=lower(r.verified_email)
      and u.email_confirmed_at is not null and u.deleted_at is null
      and (u.banned_until is null or u.banned_until<=now()) and not coalesce(u.is_anonymous,false)
  ) into recruiter;
  select jsonb_build_object('handle',p.live_handle,'name',p.snapshot->>'name','college',c.name,
    'theme',p.snapshot->>'theme','fields',(p.snapshot->'public') ||
    (case when recruiter then p.snapshot->'companies' else '{}'::jsonb end))
  into result from public.student_portfolios p
    join public.colleges c on c.id=p.college_id and c.published
    join auth.users u on u.id=p.user_id and u.deleted_at is null and (u.banned_until is null or u.banned_until<=now())
    where p.live_handle=p_handle and (p.snapshot->>'audience'='public' or recruiter)
      and not exists(select from public.college_memberships m where m.user_id=p.user_id
        and m.college_id=c.id and m.role='student' and m.status='rejected');
  return result;
end $$;
create function public.read_portfolio(p_handle text) returns jsonb
  language sql stable security invoker set search_path='' as $$
    select portfolio_private.read_portfolio(p_handle);
$$;
revoke all on function portfolio_private.read_portfolio(text), public.read_portfolio(text)
  from public,anon,authenticated;
grant execute on function portfolio_private.read_portfolio(text), public.read_portfolio(text)
  to anon,authenticated;
