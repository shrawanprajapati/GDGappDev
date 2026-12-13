-- Portfolio content is self-reported and never grants campus or club access.
alter table public.profiles
  add column bio text not null default '',
  add column about text not null default '',
  add column github text not null default '',
  add column linkedin text not null default '',
  add column skills text[] not null default '{}',
  add column interests text[] not null default '{}',
  add column clubs text[] not null default '{}',
  add column achievements text[] not null default '{}',
  add column projects jsonb not null default '[]' check (jsonb_typeof(projects) = 'array'),
  add column resume_reference text not null default '';

grant update (bio, about, github, linkedin, skills, interests, clubs, achievements,
              projects, resume_reference) on public.profiles to authenticated;
