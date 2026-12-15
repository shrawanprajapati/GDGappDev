-- Student experience data. These tables are deliberately separate from the
-- existing club/council tables so the student product can evolve independently.

create table public.student_projects (
  id text primary key,
  title text not null check (length(trim(title)) between 1 and 255),
  description text not null default '',
  posted_by_name text not null default 'Campus partner',
  posted_by uuid references public.profiles(id) on delete set null,
  project_type text not null default 'Industrial',
  domain text not null default 'General',
  status text not null default 'Open' check (status in ('Open','In Progress','Closed','Reviewing')),
  skills text[] not null default '{}',
  budget_label text not null default 'Opportunity',
  timeline text not null default 'Flexible timeline',
  expected_deliverables text not null default '',
  created_at timestamptz not null default now()
);

create table public.student_teams (
  id text primary key,
  name text not null check (length(trim(name)) between 1 and 120),
  description text not null default '',
  project_name text not null default '',
  skills text[] not null default '{}',
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.student_team_members (
  team_id text not null references public.student_teams(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  membership_role text not null default 'Member',
  joined_at timestamptz not null default now(),
  primary key (team_id, user_id)
);

create table public.student_team_invites (
  id uuid primary key default gen_random_uuid(),
  team_id text not null references public.student_teams(id) on delete cascade,
  inviter_id uuid not null references public.profiles(id) on delete cascade,
  invitee_email text not null,
  status text not null default 'Pending' check (status in ('Pending','Accepted','Declined')),
  created_at timestamptz not null default now()
);

create table public.student_project_applications (
  id uuid primary key default gen_random_uuid(),
  project_id text not null references public.student_projects(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  team_id text references public.student_teams(id) on delete set null,
  status text not null default 'Applied' check (status in ('Applied','Shortlisted','Accepted','Declined')),
  cover_note text not null default '',
  applied_at timestamptz not null default now(),
  unique (project_id, student_id, team_id)
);

create table public.student_tasks (
  id uuid primary key default gen_random_uuid(),
  project_id text references public.student_projects(id) on delete set null,
  team_id text not null references public.student_teams(id) on delete cascade,
  title text not null,
  assigned_to uuid references public.profiles(id) on delete set null,
  priority text not null default 'Med' check (priority in ('High','Med','Low')),
  status text not null default 'Pending' check (status in ('Pending','In Progress','Review','Done')),
  due_date date,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now()
);

create table public.student_milestones (
  id uuid primary key default gen_random_uuid(),
  project_id text not null references public.student_projects(id) on delete cascade,
  team_id text not null references public.student_teams(id) on delete cascade,
  title text not null,
  submission_link text not null default '',
  submission_notes text not null default '',
  status text not null default 'Submitted' check (status in ('Submitted','Approved','Changes Requested')),
  submitted_by uuid not null references public.profiles(id),
  submitted_at timestamptz not null default now()
);

create table public.student_milestone_feedback (
  id uuid primary key default gen_random_uuid(),
  milestone_id uuid not null unique references public.student_milestones(id) on delete cascade,
  reviewer_id uuid not null references public.profiles(id),
  rating smallint not null check (rating between 1 and 5),
  feedback text not null default '',
  created_at timestamptz not null default now()
);

create table public.student_events (
  id text primary key,
  title text not null,
  description text not null default '',
  category text not null default 'Campus',
  venue text not null default 'Campus',
  starts_at timestamptz not null,
  registration_url text not null default '',
  organizer_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.student_event_registrations (
  event_id text not null references public.student_events(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  registered_at timestamptz not null default now(),
  primary key (event_id, student_id)
);

create table public.student_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  detail text not null default '',
  kind text not null default 'Personal' check (kind in ('Project','Form','Campus','Personal')),
  due_at timestamptz,
  is_done boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.student_notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null default 'Campus',
  text text not null,
  route text not null default '',
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.student_issue_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  project_id text references public.student_projects(id) on delete set null,
  title text not null,
  detail text not null default '',
  status text not null default 'Open' check (status in ('Open','In Review','Resolved')),
  created_at timestamptz not null default now()
);

create table public.student_opportunities (
  id text primary key,
  kind text not null check (kind in ('Internship','Scholarship','Company','Alumni talk')),
  title text not null,
  organization text not null default '',
  description text not null default '',
  apply_link text not null default '',
  deadline timestamptz,
  created_at timestamptz not null default now()
);

create index student_projects_status on public.student_projects(status);
create index student_events_start on public.student_events(starts_at);
create index student_reminders_user_due on public.student_reminders(user_id, due_at);
create index student_notifications_user_read on public.student_notifications(user_id, is_read);

alter table public.student_projects enable row level security;
alter table public.student_teams enable row level security;
alter table public.student_team_members enable row level security;
alter table public.student_team_invites enable row level security;
alter table public.student_project_applications enable row level security;
alter table public.student_tasks enable row level security;
alter table public.student_milestones enable row level security;
alter table public.student_milestone_feedback enable row level security;
alter table public.student_events enable row level security;
alter table public.student_event_registrations enable row level security;
alter table public.student_reminders enable row level security;
alter table public.student_notifications enable row level security;
alter table public.student_issue_reports enable row level security;
alter table public.student_opportunities enable row level security;

grant select on public.student_projects, public.student_teams, public.student_team_members,
  public.student_events, public.student_opportunities to authenticated;
grant insert, update on public.student_teams to authenticated;
grant insert on public.student_team_members, public.student_team_invites to authenticated;
grant select, insert, update on public.student_tasks, public.student_milestones to authenticated;
grant select on public.student_milestone_feedback to authenticated;
grant insert on public.student_issue_reports to authenticated;
grant select, insert on public.student_project_applications to authenticated;
grant select, insert, update on public.student_event_registrations to authenticated;
grant select, insert, update on public.student_reminders to authenticated;
grant select, update on public.student_notifications to authenticated;

create policy student_projects_read on public.student_projects for select to authenticated using (true);
create policy student_teams_read on public.student_teams for select to authenticated using (true);
create policy student_team_members_read on public.student_team_members for select to authenticated using (true);
create policy student_teams_create on public.student_teams for insert to authenticated
  with check (created_by = (select auth.uid()));
create policy student_teams_update on public.student_teams for update to authenticated
  using (created_by = (select auth.uid())) with check (created_by = (select auth.uid()));
create policy student_team_members_create on public.student_team_members for insert to authenticated
  with check (exists (select 1 from public.student_teams t where t.id = team_id and t.created_by = (select auth.uid())));
create policy own_team_invites on public.student_team_invites for all to authenticated
  using (inviter_id = (select auth.uid())) with check (inviter_id = (select auth.uid()));
create policy student_events_read on public.student_events for select to authenticated using (true);
create policy student_opportunities_read on public.student_opportunities for select to authenticated using (true);

create policy team_tasks_read on public.student_tasks for select to authenticated using (
  exists (select 1 from public.student_team_members m where m.team_id = student_tasks.team_id and m.user_id = (select auth.uid()))
);
create policy team_tasks_write on public.student_tasks for insert to authenticated with check (
  created_by = (select auth.uid()) and exists (
    select 1 from public.student_team_members m where m.team_id = student_tasks.team_id and m.user_id = (select auth.uid())
  )
);
create policy team_tasks_update on public.student_tasks for update to authenticated using (
  exists (select 1 from public.student_team_members m where m.team_id = student_tasks.team_id and m.user_id = (select auth.uid()))
);

create policy team_milestones_read on public.student_milestones for select to authenticated using (
  exists (select 1 from public.student_team_members m where m.team_id = student_milestones.team_id and m.user_id = (select auth.uid()))
);
create policy team_milestones_write on public.student_milestones for insert to authenticated with check (
  submitted_by = (select auth.uid()) and exists (
    select 1 from public.student_team_members m where m.team_id = student_milestones.team_id and m.user_id = (select auth.uid())
  )
);
create policy team_feedback_read on public.student_milestone_feedback for select to authenticated using (
  exists (
    select 1 from public.student_milestones ms
    join public.student_team_members tm on tm.team_id = ms.team_id
    where ms.id = student_milestone_feedback.milestone_id and tm.user_id = (select auth.uid())
  )
);
create policy own_issue_reports on public.student_issue_reports for insert to authenticated
  with check (reporter_id = (select auth.uid()));

create policy own_project_applications_read on public.student_project_applications
  for select to authenticated using (student_id = (select auth.uid()));
create policy own_project_applications_insert on public.student_project_applications
  for insert to authenticated with check (student_id = (select auth.uid()));

create policy own_event_registrations on public.student_event_registrations
  for all to authenticated using (student_id = (select auth.uid()))
  with check (student_id = (select auth.uid()));

create policy own_reminders on public.student_reminders
  for all to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy own_notifications_read on public.student_notifications
  for select to authenticated using (user_id = (select auth.uid()));
create policy own_notifications_update on public.student_notifications
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Safe starter records for the IIT Indore preview. They contain no private data.
insert into public.student_projects
  (id, title, description, posted_by_name, project_type, domain, status, skills, budget_label, timeline, expected_deliverables)
values
  ('campus-mobility', 'Campus Mobility Platform', 'Build a live shuttle tracking experience for university students.', 'Acme Labs', 'Industrial', 'Mobile', 'Open', '{Flutter,Maps}', '₹80,000', '8 weeks', 'Working prototype and source code'),
  ('ai-resume-coach', 'AI Resume Coach', 'Create an AI-assisted resume feedback workflow for graduating students.', 'Dr. A. Sharma', 'Professor', 'AI', 'In Progress', '{Python,NLP}', 'Academic Credit', '6 weeks', 'Research report and demo'),
  ('gdg-portfolio', 'GDG Portfolio Challenge', 'Build a portfolio that showcases your best work and design thinking.', 'GDG Technical Club', 'Induction', 'Web', 'Reviewing', '{React,Design}', 'Induction Task', '1 week', 'Published portfolio')
on conflict (id) do nothing;

insert into public.student_opportunities
  (id, kind, title, organization, description)
values
  ('summer-internship', 'Internship', 'Summer Software Internship', 'Acme Labs', 'Build products with a university-facing engineering team.'),
  ('merit-scholarship', 'Scholarship', 'Institute Merit Scholarship', 'IIT Indore', 'Support for students with strong academic and community impact.'),
  ('alumni-talk-product', 'Alumni talk', 'From Campus to Product', 'UniLoop Alumni Network', 'A practical conversation about early-career product building.')
on conflict (id) do nothing;
