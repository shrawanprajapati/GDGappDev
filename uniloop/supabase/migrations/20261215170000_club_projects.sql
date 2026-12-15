-- Keep project content isolated to the club or council page that owns it.
-- The Flutter club portal reads and writes this array only on the selected row.
alter table public.clubs
  add column if not exists projects jsonb not null default '[]'::jsonb
  check (jsonb_typeof(projects) = 'array');

alter table public.councils
  add column if not exists projects jsonb not null default '[]'::jsonb
  check (jsonb_typeof(projects) = 'array');

grant update(projects) on public.clubs to authenticated;
grant update(projects) on public.councils to authenticated;
