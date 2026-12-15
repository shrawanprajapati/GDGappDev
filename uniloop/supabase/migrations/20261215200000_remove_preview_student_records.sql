-- Remove only the preview records created by the original student-experience
-- seed. User-created records are not touched.
delete from public.student_projects
where id in ('campus-mobility', 'ai-resume-coach', 'gdg-portfolio');

delete from public.student_opportunities
where id in (
  'summer-internship',
  'merit-scholarship',
  'alumni-talk-product',
  'campus-companies'
);
