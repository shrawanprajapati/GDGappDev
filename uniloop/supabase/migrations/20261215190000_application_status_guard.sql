-- Do not allow applications after a project has closed or moved into delivery.
drop policy if exists own_project_applications_insert
  on public.student_project_applications;

create policy own_project_applications_insert
  on public.student_project_applications
  for insert to authenticated
  with check (
    student_id = (select auth.uid())
    and exists (
      select 1
      from public.student_projects p
      where p.id = project_id
        and p.status in ('Open', 'Reviewing')
    )
  );
