insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('student-photos', 'student-photos', false, 5242880, array['image/png']),
       ('student-resumes', 'student-resumes', false, 10485760, array['application/pdf']);

-- One fixed object per student in each bucket. Replacements use upsert.
create policy student_files on storage.objects for all to authenticated
using (
  (bucket_id = 'student-photos' and name = (select auth.uid())::text || '/avatar.png')
  or (bucket_id = 'student-resumes' and name = (select auth.uid())::text || '/resume.pdf')
)
with check (
  (bucket_id = 'student-photos' and name = (select auth.uid())::text || '/avatar.png')
  or (bucket_id = 'student-resumes' and name = (select auth.uid())::text || '/resume.pdf')
);
