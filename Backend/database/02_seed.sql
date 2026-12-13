USE uniloop;

INSERT INTO app_users
  (id, name, email, password_hash, role, bio, about, github_url, linkedin_url, resume_name)
VALUES
  ('student-1', 'Shrawan Prajapati', 'student@loop.edu', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Student',
   'B.Tech CSE • 2nd Year • IIT Indore',
   'Passionate CSE undergrad with a knack for building scalable mobile apps. Active member of GDG. Always open to collaborating on impactful tech projects.',
   'github.com/shrawan', 'linkedin.com/in/shrawan', 'Shrawan_Resume.pdf'),
  ('student-2', 'Priya Sharma', 'priya@loop.edu', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Student',
   'B.Tech ECE • 3rd Year', 'UI/UX enthusiast and researcher.', NULL, NULL, 'Priya_Resume.pdf'),
  ('club-1', 'GDG Technical Club', 'club@loop.edu', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Club', NULL, NULL, NULL, NULL, NULL),
  ('prof-1', 'Dr. A. Sharma', 'prof@loop.edu', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Professor', NULL, NULL, NULL, NULL, NULL),
  ('alumni-1', 'Ananya Verma', 'alumni@loop.edu', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Alumni', NULL, NULL, NULL, NULL, NULL),
  ('company-1', 'Acme Labs', 'industry@company.com', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Industry', NULL, NULL, NULL, NULL, NULL),
  ('admin-1', 'UniLoop Admin', 'admin@loop.edu', '$2a$12$VflD9WTJPClVSu0.B9pL2OlJgTKs4/GapPZ44HSRIbXNB.4vHxAUS', 'Admin', NULL, NULL, NULL, NULL, NULL);

INSERT INTO resumes (user_id, file_name, is_primary)
VALUES
  ('student-1', 'Shrawan_Resume.pdf', TRUE),
  ('student-2', 'Priya_Resume.pdf', TRUE);

INSERT INTO skills (id, name)
VALUES
  ('skill-flutter', 'Flutter'),
  ('skill-dart', 'Dart'),
  ('skill-uiux', 'UI/UX'),
  ('skill-figma', 'Figma'),
  ('skill-research', 'Research'),
  ('skill-events', 'Events'),
  ('skill-technology', 'Technology'),
  ('skill-ai', 'AI'),
  ('skill-mobile', 'Mobile'),
  ('skill-maps', 'Maps'),
  ('skill-python', 'Python'),
  ('skill-nlp', 'NLP'),
  ('skill-react', 'React'),
  ('skill-design', 'Design');

INSERT INTO user_skills (user_id, skill_id)
VALUES
  ('student-1', 'skill-flutter'), ('student-1', 'skill-dart'), ('student-1', 'skill-uiux'),
  ('student-2', 'skill-figma'), ('student-2', 'skill-research'),
  ('club-1', 'skill-events'), ('club-1', 'skill-technology'),
  ('prof-1', 'skill-ai'), ('prof-1', 'skill-research'),
  ('alumni-1', 'skill-research'), ('company-1', 'skill-mobile'), ('company-1', 'skill-ai');

INSERT INTO interests (name)
VALUES ('Internship (Summer 2025)'), ('Open Source Projects'), ('UI Design');

INSERT INTO user_interests (user_id, interest_id)
SELECT 'student-1', id FROM interests WHERE name IN ('Internship (Summer 2025)', 'Open Source Projects')
UNION ALL
SELECT 'student-2', id FROM interests WHERE name = 'UI Design';

INSERT INTO portfolio_projects (user_id, title, description, technology, sort_order)
VALUES
  ('student-1', 'UniLoop App', 'A university super app ecosystem.', 'Flutter, Dart', 1),
  ('student-1', 'AI Chatbot', 'NLP based college assistant.', 'Python, OpenAI', 2);

INSERT INTO portfolio_achievements (user_id, title, sort_order)
VALUES
  ('student-1', 'Winner - Smart India Hackathon 2023', 1),
  ('student-1', 'Top 10 in Inter-College Coding Contest', 2);

INSERT INTO clubs (id, user_id, name, description, category)
VALUES ('club-1', 'club-1', 'GDG Technical Club', 'Technology and developer community.', 'Technology');

INSERT INTO club_members (club_id, user_id, membership_role)
VALUES
  ('club-1', 'student-1', 'Core Team'),
  ('club-1', 'student-2', 'Member');

INSERT INTO teams (id, name, created_by_user_id)
VALUES ('team-1', 'Vishwakarma Award Team', 'student-1');

INSERT INTO team_members (team_id, user_id, membership_role)
VALUES
  ('team-1', 'student-1', 'Lead'),
  ('team-1', 'student-2', 'Member');

INSERT INTO projects
  (id, title, description, posted_by_user_id, status, domain, budget_amount, budget_currency, compensation_label, timeline)
VALUES
  ('project-1', 'Campus Mobility Platform',
   'Build a live shuttle tracking experience for university students.',
   'company-1', 'Open', 'Mobile', 80000.00, 'INR', NULL, '8 weeks'),
  ('project-2', 'AI Resume Coach',
   'Create an AI-assisted resume feedback workflow for graduating students.',
   'prof-1', 'In Progress', 'AI', NULL, 'INR', 'Academic Credit', '6 weeks'),
  ('project-3', 'GDG Portfolio Challenge',
   'Create a portfolio for the technical club induction.',
   'club-1', 'Closed', 'Web', NULL, 'INR', 'Induction Task', '4 weeks');

INSERT INTO project_skills (project_id, skill_id)
VALUES
  ('project-1', 'skill-flutter'), ('project-1', 'skill-maps'),
  ('project-2', 'skill-python'), ('project-2', 'skill-nlp'),
  ('project-3', 'skill-react'), ('project-3', 'skill-design');

INSERT INTO reminders (user_id, title, detail, kind, is_done)
VALUES
  ('student-1', 'Submit Workspace Milestone', 'Campus Mobility Platform', 'Project', FALSE),
  ('student-1', 'Complete GDG application form', 'Technical Club induction', 'Form', FALSE),
  ('student-1', 'Attend Academic Office briefing', 'Academic Block · Room 101', 'Campus', FALSE);

INSERT INTO alumni_jobs (posted_by_user_id, title, company, apply_link, description)
VALUES
  ('alumni-1', 'Product Design Intern', 'Ananya Ventures', 'https://example.com/apply', 'Summer internship opportunity for students.');

INSERT INTO mentorship_requests (student_user_id, alumni_user_id, message)
VALUES
  ('student-2', 'alumni-1', 'I would like guidance on product internships.');
