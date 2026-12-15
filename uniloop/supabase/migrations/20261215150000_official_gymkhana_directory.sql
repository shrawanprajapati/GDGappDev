-- Official IIT Indore Students' Gymkhana directory snapshot.
-- Source: https://gymkhana.iiti.ac.in/ and its technical, cultural and sports
-- club directories. Links are public references; club content remains editable
-- by the assigned club/council administrators in Supabase.

insert into public.councils (id, college_id, name, theme_id, description)
select seed.id, c.id, seed.name, seed.theme_id, seed.description
from public.colleges c
cross join (values
  ('iiti-presidential', 'Presidential Council', 'network',
   'The Presidential Council supports the student senate and coordinates institute-wide student leadership.'),
  ('iiti-technical', 'Science and Technology Council', 'circuit',
   'A community of science and technology enthusiasts exploring the unthinkable.'),
  ('iiti-cultural', 'Cultural Council', 'stage',
   'A home for artistic expression, culture and community engagement across IIT Indore.'),
  ('iiti-sports', 'Sports Council', 'pitch',
   'The voice and face of the IIT Indore sports community.'),
  ('iiti-academic', 'Academic Council', 'terminal',
   'Student-led academic and career support across the institute.'),
  ('iiti-association', 'Counselling Outreach and Alumni Council', 'bloom',
   'A bridge to counselling resources, outreach partners and the IIT Indore alumni network.')
) as seed(id, name, theme_id, description)
where c.slug = 'iiti'
on conflict (id) do update set
  name = excluded.name,
  theme_id = excluded.theme_id,
  description = excluded.description;

with directory (id, council_id, name, description, theme_id, links) as (values
  ('iiti-astronomy', 'iiti-technical', 'Astronomy Club', 'Explore space and the night sky through observation, discussion and campus stargazing.', 'orbit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/astronomyclub_iiti/"}'::jsonb),
  ('iiti-aeromodelling', 'iiti-technical', 'The Aeromodelling Club', 'Design, build and fly aircraft while learning practical engineering and teamwork.', 'circuit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/aeroclub_iiti/"}'::jsonb),
  ('iiti-biocrats', 'iiti-technical', 'Biocrats Club', 'Explore biology, biotechnology and interdisciplinary science through hands-on learning.', 'bloom', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/biocrats_iiti/"}'::jsonb),
  ('iiti-cfa', 'iiti-technical', 'CFA', 'A technical community for finance, analytics and quantitative thinking.', 'network', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/cfaclub_iiti/"}'::jsonb),
  ('iiti-concreate', 'iiti-technical', 'Concreate Club', 'Build, experiment and solve real-world civil engineering and concrete challenges.', 'circuit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/concreate_iiti/"}'::jsonb),
  ('iiti-cynaptics', 'iiti-technical', 'Cynaptics Club', 'A community exploring artificial intelligence, machine learning and creative computing.', 'terminal', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","website":"https://cynaptics.vercel.app/"}'::jsonb),
  ('iiti-electronics', 'iiti-technical', 'Electronics Club', 'Learn electronics, embedded systems and hardware through projects and workshops.', 'circuit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/electronics_club_iiti/"}'::jsonb),
  ('iiti-gdg', 'iiti-technical', 'Google Developer Group', 'Developers interested in Google technologies, workshops, hackathons, study jams and tech talks.', 'pixel', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","website":"https://gdsc.community.dev/indian-institute-of-technology-indore-india/"}'::jsonb),
  ('iiti-infinitrix', 'iiti-technical', 'Infinitrix - The Math Club', 'Make mathematics approachable through problem solving, talks and collaborative exploration.', 'orbit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/math_club_iiti/"}'::jsonb),
  ('iiti-ivdc', 'iiti-technical', 'IVDC - Intelligent Vehicle Design Club', 'Design intelligent vehicles and learn through applied mobility and engineering projects.', 'circuit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/ivdc_iiti/"}'::jsonb),
  ('iiti-metacryst', 'iiti-technical', 'Metacryst Club', 'Explore cybersecurity, computing and responsible technology practice.', 'terminal', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","website":"https://metacryst.iiti.ac.in/"}'::jsonb),
  ('iiti-programming', 'iiti-technical', 'The Programming Club', 'Practice competitive programming, solve problems together and build software.', 'terminal', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","website":"https://progclub.iiti.ac.in/"}'::jsonb),
  ('iiti-quantum-computing', 'iiti-technical', 'Quantum Computing', 'Learn the ideas and applications shaping the next generation of computation.', 'orbit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/quantum_computing_iiti/"}'::jsonb),
  ('iiti-robotics', 'iiti-technical', 'Robotics Club', 'Build robots and experiment with electronics, hardware and automation.', 'circuit', '{"source":"https://gymkhana.iiti.ac.in/technicals/clubs/","instagram":"https://www.instagram.com/roboticsclub_iitindore/"}'::jsonb),

  ('iiti-aaina', 'iiti-cultural', 'Aaina Club', 'Celebrate expression, performance and the many stories of campus life.', 'stage', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/dramaticsclubiiti/"}'::jsonb),
  ('iiti-avana', 'iiti-cultural', 'Avana Club', 'Create spaces for cultural expression, collaboration and community.', 'bloom', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/avana_iiti/"}'::jsonb),
  ('iiti-cinephiles', 'iiti-cultural', 'Cinephiles', 'Discuss, create and celebrate the art of cinema and visual storytelling.', 'stage', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/cinephiles_iiti/"}'::jsonb),
  ('iiti-d-alpha-crewz', 'iiti-cultural', 'D'' Alpha Crewz', 'Bring energy, movement and performance to campus events.', 'motion', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/d_alphazcrew/"}'::jsonb),
  ('iiti-debating', 'iiti-cultural', 'The Debating Society', 'Build confidence, critical thinking and respectful public dialogue.', 'network', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/debsociiti/"}'::jsonb),
  ('iiti-ebsb', 'iiti-cultural', 'EBSB Club', 'Create cultural exchange and celebrate the diversity of India.', 'bloom', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/ebsbclub_iiti/"}'::jsonb),
  ('iiti-gaming', 'iiti-cultural', 'Gaming Club', 'Connect through games, strategy, competition and playful creativity.', 'pixel', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/gamingclubiiti/"}'::jsonb),
  ('iiti-kalakriti', 'iiti-cultural', 'Kalakriti Club', 'Explore visual art, craft and creative practice across campus.', 'bloom', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/kalakriti_iiti/"}'::jsonb),
  ('iiti-literary', 'iiti-cultural', 'Literary Club', 'Read, write and share ideas through literature and conversation.', 'network', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/thelitclub.iiti/"}'::jsonb),
  ('iiti-mystic-hues', 'iiti-cultural', 'Mystic Hues', 'Find colour, creativity and visual expression in student life.', 'bloom', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/mystichues/"}'::jsonb),
  ('iiti-music', 'iiti-cultural', 'Music Club', 'Find singers and instrumentalists for jam sessions and live performances.', 'sound', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/themusicclub.iiti/"}'::jsonb),
  ('iiti-prakriti', 'iiti-cultural', 'Prakriti', 'Connect with nature, sustainability and thoughtful campus living.', 'bloom', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/prakriti.iiti/"}'::jsonb),
  ('iiti-quiz', 'iiti-cultural', 'The Quiz Club', 'Stay curious, learn widely and compete through questions and ideas.', 'network', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/thequizclub_iiti/"}'::jsonb),
  ('iiti-srijan', 'iiti-cultural', 'Srijan', 'Create, collaborate and bring new cultural ideas to life.', 'stage', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/srijan_iit_indore/"}'::jsonb),
  ('iiti-vlr', 'iiti-cultural', 'VLR Club', 'Explore visual language, design and creative communication.', 'pixel', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/vlr_iiti/"}'::jsonb),
  ('iiti-fashion', 'iiti-cultural', 'Fashion Club', 'Express identity, styling and design through fashion and performance.', 'motion', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/drapes.collective/"}'::jsonb),
  ('iiti-nrityanjali', 'iiti-cultural', 'Nrityanjali', 'Celebrate Indian dance, rhythm and performance.', 'motion', '{"source":"https://gymkhana.iiti.ac.in/culturals/clubs/","instagram":"https://www.instagram.com/iiti_nrityanjali/"}'::jsonb),

  ('iiti-athletics', 'iiti-sports', 'Athletics Club', 'Train, compete and grow through track and field at IIT Indore.', 'track', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","website":"https://people.iiti.ac.in/~sports/athletics/athletics.php"}'::jsonb),
  ('iiti-aquatics', 'iiti-sports', 'Aquatics Club', 'Build fitness and discipline through swimming and aquatic sports.', 'track', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","website":"https://people.iiti.ac.in/~sports/aquatics/aquatics.php"}'::jsonb),
  ('iiti-badminton', 'iiti-sports', 'Badminton Club', 'Play, train and compete as part of the IIT Indore sports community.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/badmintonclub_iiti/"}'::jsonb),
  ('iiti-basketball', 'iiti-sports', 'Basketball Club', 'Build teamwork, fitness and competitive spirit on the court.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/club_basketball_iiti/"}'::jsonb),
  ('iiti-chess', 'iiti-sports', 'Chess Club', 'Develop strategy, focus and community through the game of chess.', 'network', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/theberserkers_iiti/"}'::jsonb),
  ('iiti-cricket', 'iiti-sports', 'Cricket Club', 'Follow the institute cricket team and its matches.', 'crease', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/cricket_iiti/"}'::jsonb),
  ('iiti-football', 'iiti-sports', 'Football Club', 'Follow the institute football team on and off the pitch.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/football_club_iiti/"}'::jsonb),
  ('iiti-tennis', 'iiti-sports', 'Tennis Club', 'Train and compete through tennis at IIT Indore.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/tennis_iiti/"}'::jsonb),
  ('iiti-table-tennis', 'iiti-sports', 'Table Tennis Club', 'Find fast rallies, regular practice and a welcoming sports community.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/table_tennis_iiti/"}'::jsonb),
  ('iiti-volleyball', 'iiti-sports', 'Volleyball Club', 'Build coordination, fitness and team spirit through volleyball.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/volleyball.iiti/"}'::jsonb),
  ('iiti-weightlifting', 'iiti-sports', 'Weightlifting Club', 'Develop strength, discipline and healthy training habits.', 'track', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/"}'::jsonb),
  ('iiti-hockey', 'iiti-sports', 'Hockey Club', 'Train and compete through institute hockey.', 'pitch', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/","instagram":"https://www.instagram.com/hockey_iiti/"}'::jsonb),
  ('iiti-cycling', 'iiti-sports', 'Cycling Club', 'Explore endurance, fitness and campus community on two wheels.', 'track', '{"source":"https://gymkhana.iiti.ac.in/sports/clubs/"}'::jsonb)
)
insert into public.clubs (id, council_id, name, description, theme_id, links)
select id, council_id, name, description, theme_id, links
from directory
on conflict (id) do update set
  council_id = excluded.council_id,
  name = excluded.name,
  description = excluded.description,
  theme_id = excluded.theme_id,
  links = excluded.links;

-- A verified college admin can manage every club and council in that college.
-- This supplements (and does not remove) explicit club_admins assignments.
create policy edit_verified_college_admin_clubs on public.clubs
  for update to authenticated
  using (exists (
    select 1
    from public.councils c
    join public.college_memberships m on m.college_id = c.college_id
    where c.id = clubs.council_id
      and m.user_id = (select auth.uid())
      and m.role = 'admin'
      and m.status = 'verified'
  ))
  with check (exists (
    select 1
    from public.councils c
    join public.college_memberships m on m.college_id = c.college_id
    where c.id = clubs.council_id
      and m.user_id = (select auth.uid())
      and m.role = 'admin'
      and m.status = 'verified'
  ));

create policy edit_verified_college_admin_councils on public.councils
  for update to authenticated
  using (exists (
    select 1 from public.college_memberships m
    where m.college_id = councils.college_id
      and m.user_id = (select auth.uid())
      and m.role = 'admin'
      and m.status = 'verified'
  ))
  with check (exists (
    select 1 from public.college_memberships m
    where m.college_id = councils.college_id
      and m.user_id = (select auth.uid())
      and m.role = 'admin'
      and m.status = 'verified'
  ));
