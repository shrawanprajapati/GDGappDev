create table public.councils (
  id text primary key,
  college_id uuid not null references public.colleges on delete cascade,
  name text not null,
  unique(college_id, name)
);
create table public.clubs (
  id text primary key,
  council_id text not null references public.councils on delete cascade,
  name text not null check (length(trim(name)) between 1 and 80),
  description text not null check (length(trim(description)) between 1 and 3000),
  events jsonb not null default '[]' check (jsonb_typeof(events)='array'),
  team jsonb not null default '[]' check (jsonb_typeof(team)='array'),
  highlights text[] not null default '{}',
  links jsonb not null default '{}' check (jsonb_typeof(links)='object'),
  revision integer not null default 1
);
create index clubs_by_council on public.clubs(council_id);
create table public.club_admins (
  club_id text not null references public.clubs on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  primary key (club_id,user_id)
);
create index club_admins_by_user on public.club_admins(user_id);

alter table public.councils enable row level security;
alter table public.clubs enable row level security;
alter table public.club_admins enable row level security;
revoke all on public.councils,public.clubs,public.club_admins from public,anon,authenticated;
grant select on public.councils,public.clubs to anon,authenticated;
grant select on public.club_admins to authenticated;
grant update(name,description,events,team,highlights,links) on public.clubs to authenticated;

create policy published_councils on public.councils for select to anon,authenticated
  using (exists (select 1 from public.colleges c where c.id=college_id and c.published));
create policy published_clubs on public.clubs for select to anon,authenticated
  using (exists (select 1 from public.councils c where c.id=council_id));
create policy own_admin_assignments on public.club_admins for select to authenticated
  using (user_id=(select auth.uid()));
create policy edit_assigned_club on public.clubs for update to authenticated
  using (id in (select club_id from public.club_admins where user_id=(select auth.uid())));

create function uniloop_private.bump_club_revision() returns trigger
language plpgsql set search_path='' as $$
begin
  new.revision := old.revision + 1;
  return new;
end;
$$;
create trigger bump_club_revision before update on public.clubs
for each row execute function uniloop_private.bump_club_revision();

insert into public.councils(id,college_id,name)
select 'iiti-technical',id,'Technical Council' from public.colleges where slug='iiti';
insert into public.clubs(id,council_id,name,description)
values ('iiti-gdg','iiti-technical','Google Developer Group',
'Google Developer Groups (GDG) is a community of developers interested in Google technologies. We organize workshops, hackathons, study jams and tech talks at IIT Indore.');

alter publication supabase_realtime add table public.clubs, public.councils;
