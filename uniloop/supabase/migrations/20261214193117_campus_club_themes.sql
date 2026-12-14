-- Theme IDs are stable presentation choices, independent of names and permissions.
create table public.club_themes (
  id text primary key,
  name text not null,
  is_free boolean not null default true
);
alter table public.club_themes enable row level security;
revoke all on public.club_themes from public,anon,authenticated;
grant select on public.club_themes to anon,authenticated;
create policy read_themes on public.club_themes for select to anon,authenticated using (true);
insert into public.club_themes(id,name) values
  ('pixel','Pixel'),('terminal','Terminal'),('circuit','Circuit'),('orbit','Orbit'),
  ('sound','Soundwave'),('motion','Motion'),('stage','Stage'),('crease','Crease'),
  ('pitch','Pitch'),('track','Track'),('network','Network'),('bloom','Bloom');

alter table public.clubs add column theme_id text not null default 'network' references public.club_themes;
alter table public.councils
  add column theme_id text not null default 'network' references public.club_themes,
  add column description text not null default '' check(length(description)<=3000),
  add column events jsonb not null default '[]' check(jsonb_typeof(events)='array'),
  add column team jsonb not null default '[]' check(jsonb_typeof(team)='array'),
  add column highlights text[] not null default '{}',
  add column links jsonb not null default '{}' check(jsonb_typeof(links)='object'),
  add column revision integer not null default 1;
create index club_theme_usage on public.clubs(theme_id);
create index council_theme_usage on public.councils(theme_id);

-- Only set the new metadata on existing records. Never replace GDG content.
update public.clubs set theme_id='pixel' where id='iiti-gdg';
update public.councils set theme_id='circuit',
  description='Explore software, robotics and astronomy at IIT Indore.'
  where id='iiti-technical';
insert into public.councils(id,college_id,name,theme_id,description)
select seed.id,c.id,seed.name,seed.theme,seed.description
from public.colleges c cross join (values
  ('iiti-cultural','Cultural Council','stage','Meet the musicians, dancers and theatre artists of IIT Indore.'),
  ('iiti-sports','Sports Council','pitch','Find institute teams, training sessions and competitions.'),
  ('iiti-association','Association','network','Stay connected with alumni and find student support.')
) seed(id,name,theme,description) where c.slug='iiti'
on conflict (id) do nothing;

insert into public.clubs(id,council_id,name,description,theme_id) values
 ('iiti-programming','iiti-technical','Programming Club','Practice competitive programming, solve problems together and build software.','terminal'),
 ('iiti-robotics','iiti-technical','Robotics Club','Build robots and experiment with electronics, hardware and automation.','circuit'),
 ('iiti-astronomy','iiti-technical','Astronomy Club','Explore space and the night sky through campus stargazing.','orbit'),
 ('iiti-music','iiti-cultural','Music Club','Find singers and instrumentalists for jam sessions and live performances.','sound'),
 ('iiti-dance','iiti-cultural','Dance Club','Explore choreography, street dance and performances on campus.','motion'),
 ('iiti-drama','iiti-cultural','Drama Club','Discover acting, stagecraft and student theatre.','stage'),
 ('iiti-cricket','iiti-sports','Cricket Team','Follow the institute cricket team and its matches.','crease'),
 ('iiti-football','iiti-sports','Football Team','Follow the institute football team on and off the pitch.','pitch'),
 ('iiti-athletics','iiti-sports','Athletics Team','Explore track and field events at IIT Indore.','track'),
 ('iiti-alumni','iiti-association','Alumni Connect','Meet IIT Indore alumni and learn from their experiences.','network'),
 ('iiti-counselling','iiti-association','Counselling Cell','Find information about counselling and student wellbeing on campus.','bloom')
on conflict (id) do nothing;

create table public.council_admins (
  council_id text not null references public.councils on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  primary key (council_id,user_id)
);
create index council_admins_by_user on public.council_admins(user_id);
alter table public.council_admins enable row level security;
revoke all on public.council_admins from public,anon,authenticated;
grant select on public.council_admins to authenticated;
create policy own_council_admin_assignments on public.council_admins for select to authenticated
  using (user_id=(select auth.uid()));
grant update(name,description,events,team,highlights,links,theme_id) on public.councils to authenticated;
grant update(theme_id) on public.clubs to authenticated;
create policy edit_assigned_council on public.councils for update to authenticated
  using (id in (select council_id from public.council_admins where user_id=(select auth.uid())))
  with check (length(trim(name)) between 1 and 80 and length(trim(description))>0
    and id in (select council_id from public.council_admins where user_id=(select auth.uid())));
create trigger bump_council_revision before update on public.councils
  for each row execute function uniloop_private.bump_club_revision();

-- Future paid themes remain unavailable until an entitlement policy is added.
create function uniloop_private.check_theme_selection() returns trigger
language plpgsql set search_path='' as $$
begin
  if new.theme_id is distinct from old.theme_id and not exists
    (select from public.club_themes where id=new.theme_id and is_free) then
    raise insufficient_privilege using message='Theme is unavailable';
  end if;
  return new;
end $$;
revoke all on function uniloop_private.check_theme_selection() from public,anon,authenticated;
create trigger check_club_theme before update of theme_id on public.clubs
  for each row execute function uniloop_private.check_theme_selection();
create trigger check_council_theme before update of theme_id on public.councils
  for each row execute function uniloop_private.check_theme_selection();
