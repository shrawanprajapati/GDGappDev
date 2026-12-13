create table public.colleges (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null check (slug ~ '^[a-z0-9-]+$'),
  name text not null,
  published boolean not null default false
);

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 100),
  created_at timestamptz not null default now()
);

create table public.college_memberships (
  user_id uuid not null references public.profiles on delete cascade,
  college_id uuid not null references public.colleges on delete cascade,
  role text not null default 'student' check (role in ('student','professor','alumni','admin')),
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  created_at timestamptz not null default now(),
  primary key (user_id, college_id, role)
);
create index memberships_by_college on public.college_memberships (college_id, status);

-- Only copy a display label. Identity metadata never grants permissions.
create schema if not exists uniloop_private;
revoke all on schema uniloop_private from public, anon, authenticated;
create function uniloop_private.create_profile() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, left(coalesce(nullif(trim(new.raw_user_meta_data->>'full_name'), ''), 'UniLoop member'), 100));
  return new;
end;
$$;
revoke all on function uniloop_private.create_profile() from public, anon, authenticated;
create trigger uniloop_new_user after insert on auth.users
  for each row execute function uniloop_private.create_profile();
insert into public.profiles (id, display_name)
select id, left(coalesce(nullif(trim(raw_user_meta_data->>'full_name'), ''), 'UniLoop member'), 100)
from auth.users;

alter table public.colleges enable row level security;
alter table public.profiles enable row level security;
alter table public.college_memberships enable row level security;
revoke all on public.colleges, public.profiles, public.college_memberships from public, anon, authenticated;
grant select on public.colleges to anon, authenticated;
grant select, update (display_name) on public.profiles to authenticated;
grant select, insert (user_id, college_id) on public.college_memberships to authenticated;

create policy published_colleges on public.colleges for select to anon, authenticated
  using (published);
create policy own_profile on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy edit_own_name on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
create policy own_memberships on public.college_memberships for select to authenticated
  using (user_id = (select auth.uid()));
create policy request_student_access on public.college_memberships for insert to authenticated
  with check (user_id = (select auth.uid()) and role = 'student' and status = 'pending'
    and exists (select 1 from public.colleges c where c.id = college_id and c.published));

insert into public.colleges (slug, name, published)
values ('iiti', 'IIT Indore', true);
