-- Retain access to previously uploaded private PDFs. Only avatars are writable.
alter policy student_files on storage.objects
  with check (
    bucket_id = 'student-photos'
    and name = (select auth.uid())::text || '/avatar.png'
  );

-- A resume is optional. Only accept Google Drive file or Google Docs URLs.
-- Leave pre-existing legacy references untouched during unrelated profile edits.
create function uniloop_private.check_resume_link() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.resume_reference is distinct from old.resume_reference
     and new.resume_reference <> '' and (
       length(new.resume_reference) > 2048
       or new.resume_reference !~* '^https://(drive\.google\.com/(file/(u/[0-9]+/)?d/[a-z0-9_-]+(/(view|preview|edit)?)?([?#][^[:space:]]*)?|open\?id=[a-z0-9_-]+([&#][^[:space:]]*)?)|docs\.google\.com/document/(u/[0-9]+/)?d/[a-z0-9_-]+(/(view|preview|edit)?)?([?#][^[:space:]]*)?)$'
     ) then
    raise check_violation using message='Enter a Google Drive file or Google Docs link';
  end if;
  return new;
end;
$$;
revoke all on function uniloop_private.check_resume_link() from public, anon, authenticated;
create trigger check_resume_link before update of resume_reference on public.profiles
  for each row execute function uniloop_private.check_resume_link();
