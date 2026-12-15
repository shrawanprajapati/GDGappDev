-- Club and council event posts are mirrored into the student calendar.
-- The source columns keep the two views connected without duplicating ownership.
alter table public.student_events
  add column if not exists source_page_id text,
  add column if not exists source_page_kind text,
  add column if not exists source_page_name text;

alter table public.student_events
  add constraint student_events_source_kind_check
  check (source_page_kind is null or source_page_kind in ('club', 'council'));

create index if not exists student_events_source_page
  on public.student_events(source_page_kind, source_page_id);

grant insert, update, delete on public.student_events to authenticated;

create policy club_admin_student_events_insert on public.student_events
  for insert to authenticated
  with check (
    organizer_id = (select auth.uid())
    and (
      (
        source_page_kind = 'club'
        and exists (
          select 1
          from public.club_admins a
          where a.club_id = source_page_id
            and a.user_id = (select auth.uid())
        )
      )
      or (
        source_page_kind = 'council'
        and exists (
          select 1
          from public.council_admins a
          where a.council_id = source_page_id
            and a.user_id = (select auth.uid())
        )
      )
      or (
        source_page_kind = 'club'
        and exists (
          select 1
          from public.clubs c
          join public.councils co on co.id = c.council_id
          join public.college_memberships m on m.college_id = co.college_id
          where c.id = source_page_id
            and m.user_id = (select auth.uid())
            and m.role = 'admin'
            and m.status = 'verified'
        )
      )
      or (
        source_page_kind = 'council'
        and exists (
          select 1
          from public.councils c
          join public.college_memberships m on m.college_id = c.college_id
          where c.id = source_page_id
            and m.user_id = (select auth.uid())
            and m.role = 'admin'
            and m.status = 'verified'
        )
      )
    )
  );

create policy club_admin_student_events_update on public.student_events
  for update to authenticated
  using (
    (
      source_page_kind = 'club'
      and exists (
        select 1 from public.club_admins a
        where a.club_id = source_page_id and a.user_id = (select auth.uid())
      )
    )
    or (
      source_page_kind = 'council'
      and exists (
        select 1 from public.council_admins a
        where a.council_id = source_page_id and a.user_id = (select auth.uid())
      )
    )
    or (
      source_page_kind = 'club'
      and exists (
        select 1
        from public.clubs c
        join public.councils co on co.id = c.council_id
        join public.college_memberships m on m.college_id = co.college_id
        where c.id = source_page_id and m.user_id = (select auth.uid())
          and m.role = 'admin' and m.status = 'verified'
      )
    )
    or (
      source_page_kind = 'council'
      and exists (
        select 1
        from public.councils c
        join public.college_memberships m on m.college_id = c.college_id
        where c.id = source_page_id and m.user_id = (select auth.uid())
          and m.role = 'admin' and m.status = 'verified'
      )
    )
  )
  with check (organizer_id = (select auth.uid()));

create policy club_admin_student_events_delete on public.student_events
  for delete to authenticated
  using (
    (
      source_page_kind = 'club'
      and exists (
        select 1 from public.club_admins a
        where a.club_id = source_page_id and a.user_id = (select auth.uid())
      )
    )
    or (
      source_page_kind = 'council'
      and exists (
        select 1 from public.council_admins a
        where a.council_id = source_page_id and a.user_id = (select auth.uid())
      )
    )
    or (
      source_page_kind = 'club'
      and exists (
        select 1
        from public.clubs c
        join public.councils co on co.id = c.council_id
        join public.college_memberships m on m.college_id = co.college_id
        where c.id = source_page_id and m.user_id = (select auth.uid())
          and m.role = 'admin' and m.status = 'verified'
      )
    )
    or (
      source_page_kind = 'council'
      and exists (
        select 1
        from public.councils c
        join public.college_memberships m on m.college_id = c.college_id
        where c.id = source_page_id and m.user_id = (select auth.uid())
          and m.role = 'admin' and m.status = 'verified'
      )
    )
  );

-- Remove only the known preview records from the first student-experience seed.
-- Club/council data and any real event created by a user are untouched.
delete from public.student_events
where id in ('tech-fest-2024', 'campus-hackathon', 'spandan-cultural');
