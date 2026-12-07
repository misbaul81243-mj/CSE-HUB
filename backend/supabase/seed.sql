-- ============================================================================
-- CSE HUB — Supabase Initial Seed Data
-- Run AFTER schema.sql in Supabase Dashboard -> SQL Editor -> New Query
-- Seeds: 2 Protected Super Admins, 7 Clubs, 14 Club GS & AGS, Executives,
-- Students, Events, Classes, Approvals, Dynamic Team Competitions & Audit Logs.
-- ============================================================================

-- 1. SEED 7 CSE CLUBS
INSERT INTO public.clubs (
  id, name, short_name, tagline, description, meeting_schedule, room_location,
  faculty_advisor, member_count, resource_category, tenure,
  gs_name, gs_student_id, ags_name, ags_student_id, former_leaders, activities, achievements
) VALUES
(
  'club_programming', 'Programming Club', 'Programming',
  'Sharpen algorithms, conquer ICPC & build problem-solving mastery.',
  'The CSE Programming Club nurtures competitive programming excellence, algorithmic thinking, and ICPC regional training.',
  'Every Tuesday & Thursday · 4:00 PM', 'Algorithm Lab 302, CSE Building',
  'Dr. Mahmudul Hasan', 248, 'Programming', '2026-2027 Committee',
  'Tanvir Ahmed', 'CSE-2004011', 'Nusrat Jahan', 'CSE-2104022',
  ARRAY['Rezaul Karim (GS 2025)', 'Tariq Aziz (AGS 2025)'],
  ARRAY['Weekly Rated Contests', 'ICPC Mock Series', 'DP Mentorship Circles'],
  ARRAY['National ICPC Regional 6th Place (2026)', 'Inter-University Champion (2025)']
),
(
  'club_web', 'Web Development Club', 'Web Dev',
  'Design and ship scalable full-stack web & cross-platform apps.',
  'Full-stack engineers, UI/UX designers, and DevOps builders shipping real university tools.',
  'Every Wednesday · 3:30 PM', 'Software Studio 405, CSE Building',
  'Prof. Farzana Akter', 215, 'Web Development', '2026-2027 Committee',
  'Mehedi Hasan', 'CSE-2004018', 'Lamia Chowdhury', 'CSE-2104031',
  ARRAY['Sabit Hasan (GS 2025)'],
  ARRAY['Full-Stack Sprints', 'UI/UX Design Systems', 'Cloud & Docker Labs'],
  ARRAY['Winner - National University Hackathon 2026']
),
(
  'club_robotics', 'Robotics Club', 'Robotics',
  'Engineer autonomous bots, embedded IoT systems, and smart hardware.',
  'Bridging computer science with electronics, ESP32 IoT, ROS2 navigation, and autonomous rovers.',
  'Every Monday & Friday · 4:30 PM', 'Robotics & IoT Makerspace 108',
  'Dr. Kamrul Islam', 164, 'Robotics', '2026-2027 Committee',
  'Shafiqur Rahman', 'CSE-2004029', 'Fariha Nawar', 'CSE-2104044',
  ARRAY['Mahin Chowdhury (GS 2025)'],
  ARRAY['ESP32 & STM32 Labs', 'Line Follower Fabrication', 'ROS2 Simulation'],
  ARRAY['Champion - National Line Follower Challenge 2026']
),
(
  'club_cyber', 'Cyber Security Club', 'Cyber Sec',
  'Defend networks, practice ethical hacking & dominate CTF arenas.',
  'Training ethical hackers, CTF players, and security researchers inside authorized lab VMs.',
  'Every Thursday · 5:00 PM', 'Network & Security Lab 310',
  'Dr. Sabrina Karim', 152, 'Cyber Security', '2026-2027 Committee',
  'Imran Hossain', 'CSE-2004035', 'Anika Tabassum', 'CSE-2104019',
  ARRAY['Kazi Nabil (GS 2025)'],
  ARRAY['Bi-Weekly CTF Practice', 'OWASP Top 10 Audits', 'Forensics Labs'],
  ARRAY['Top 3 University Team - National Cyber Drill 2026']
),
(
  'club_cultural', 'Cultural & Sports Club', 'Cultural',
  'Celebrate creativity, teamwork, campus sports & CSE community spirit.',
  'Organizing CSE Fest cultural nights, futsal & cricket cups, photography exhibitions, and esports.',
  'Every Sunday · 4:00 PM', 'Student Commons & Central Field',
  'Md. Tariqul Islam', 290, 'Programming', '2026-2027 Committee',
  'Maliha Noor', 'CSE-2004041', 'Sajidul Haque', 'CSE-2104050',
  ARRAY['Tanjim Mahmud (GS 2025)'],
  ARRAY['Annual CSE Cultural Gala', 'Inter-Batch Futsal & Cricket', 'Esports Arena'],
  ARRAY['Champions - Inter-Departmental Football Cup 2026']
),
(
  'club_math', 'Math Club', 'Math Club',
  'Explore discrete structures, probability, linear algebra & olympiad math.',
  'Connecting mathematical elegance with computing, olympiad proofs, and linear algebra for ML.',
  'Every Tuesday · 2:30 PM', 'Seminar Room 204, CSE Building',
  'Dr. Ashfaqur Rahman', 138, 'Mathematics', '2026-2027 Committee',
  'Rashedul Karim', 'CSE-2004007', 'Humayra Aziz', 'CSE-2104012',
  ARRAY['Arifuzzaman Khan (GS 2025)'],
  ARRAY['Math Olympiad Colloquium', 'Discrete Math Study Circles', 'Integration Bee'],
  ARRAY['3 Gold Medals - National Undergraduate Math Olympiad 2026']
),
(
  'club_ai', 'Artificial Intelligence Club', 'AI Club',
  'Research machine learning, LLMs, computer vision & intelligent agents.',
  'Hands-on PyTorch labs, RAG & LLM engineering, Kaggle datathons, and faculty-guided AI research.',
  'Every Wednesday & Saturday · 4:30 PM', 'AI & Data Science Lab 501',
  'Prof. Dr. Nabila Tasnim', 276, 'Artificial Intelligence', '2026-2027 Committee',
  'Zarin Tasnim', 'CSE-2004003', 'Mahfuzur Rahman', 'CSE-2004014',
  ARRAY['Dr. Nafisa Zaman (Founding GS)'],
  ARRAY['Research Paper Reading', 'PyTorch & LLM Labs', 'Kaggle Datathon Squads'],
  ARRAY['Best Undergraduate Paper - IEEE Student Symposium 2026']
)
ON CONFLICT (id) DO NOTHING;

-- 2. SEED 2 PROTECTED SUPER ADMINS + 14 CLUB GS/AGS + EXECUTIVE + STUDENT
INSERT INTO public.users (
  id, name, student_id, email, batch, session, role, managed_club_id, permissions, is_protected
) VALUES
(
  'acc_super_creator', 'App Creator (System Admin)', 'SYS-ADMIN-01', 'creator@csehub.univ.edu',
  'CSE Lead Dev', 'System Governance', 'superAdminCreator', NULL,
  ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], TRUE
),
(
  'acc_super_chairman', 'Prof. Dr. Mahmudul Hasan', 'FAC-CSE-CHAIR', 'chairman.cse@univ.edu',
  'Department Chairman', 'Dept. of CSE', 'superAdminChairman', NULL,
  ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], TRUE
),
('acc_gs_programming', 'Tanvir Ahmed', 'CSE-2004011', 'tanvir.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_programming', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_programming', 'Nusrat Jahan', 'CSE-2104022', 'nusrat.ags@cse.univ.edu', 'Batch 21', '2021-2022', 'clubAGS', 'club_programming', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_gs_web', 'Mehedi Hasan', 'CSE-2004018', 'mehedi.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_web', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_web', 'Lamia Chowdhury', 'CSE-2104031', 'lamia.ags@cse.univ.edu', 'Batch 21', '2021-2022', 'clubAGS', 'club_web', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_gs_robotics', 'Shafiqur Rahman', 'CSE-2004029', 'shafiq.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_robotics', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_robotics', 'Fariha Nawar', 'CSE-2104044', 'fariha.ags@cse.univ.edu', 'Batch 21', '2021-2022', 'clubAGS', 'club_robotics', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_gs_cyber', 'Imran Hossain', 'CSE-2004035', 'imran.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_cyber', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_cyber', 'Anika Tabassum', 'CSE-2104019', 'anika.ags@cse.univ.edu', 'Batch 21', '2021-2022', 'clubAGS', 'club_cyber', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_gs_cultural', 'Maliha Noor', 'CSE-2004041', 'maliha.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_cultural', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_cultural', 'Sajidul Haque', 'CSE-2104050', 'sajidul.ags@cse.univ.edu', 'Batch 21', '2021-2022', 'clubAGS', 'club_cultural', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_gs_math', 'Rashedul Karim', 'CSE-2004007', 'rashed.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_math', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_math', 'Humayra Aziz', 'CSE-2104012', 'humayra.ags@cse.univ.edu', 'Batch 21', '2021-2022', 'clubAGS', 'club_math', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_gs_ai', 'Zarin Tasnim', 'CSE-2004003', 'zarin.gs@cse.univ.edu', 'Batch 20', '2020-2021', 'clubGS', 'club_ai', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_ags_ai', 'Mahfuzur Rahman', 'CSE-2004014', 'mahfuz.ags@cse.univ.edu', 'Batch 20', '2020-2021', 'clubAGS', 'club_ai', ARRAY['noticeManagement','memberCoordination','classWorkshopManagement','contestManagement','eventManagement','teamManagement'], FALSE),
('acc_exec_ai', 'Sanzida Afrin', 'CSE-2104061', 'sanzida.exec@cse.univ.edu', 'Batch 21', '2021-2022', 'clubExecutive', 'club_ai', ARRAY['classWorkshopManagement','teamManagement','noticeManagement'], FALSE),
('acc_student_arafat', 'Arafat Rahman', 'CSE-2204015', 'arafat.rahman@cse.univ.edu', 'Batch 22', '2022-2023', 'student', NULL, '{}', FALSE)
ON CONFLICT (id) DO NOTHING;

-- 3. SEED DYNAMIC TEAM COMPETITIONS
INSERT INTO public.team_competitions (
  id, club_id, club_name, title, preset, description,
  min_team_size, max_team_size, team_formation_deadline, registration_deadline, eligibility, suggested_roles
) VALUES
(
  'comp_hackathon_2026', 'club_ai', 'Artificial Intelligence Club',
  'Smart Campus AI & Mobile Hackathon 2026', 'hackathon',
  'Build an AI-powered mobile or web solution for university life in 24 hours. Teams must have 4 to 5 CSE students.',
  4, 5, 'Dec 18, 2026', 'Dec 20, 2026', 'All undergraduate CSE batches (Batch 20-24)',
  ARRAY['Flutter / Mobile', 'Backend / API', 'AI / ML', 'UI/UX Design']
),
(
  'comp_icpc_2026', 'club_programming', 'Programming Club',
  'ICPC Winter Regional Selection (3-Member Squads)', 'icpcContest',
  'Official ICPC ruleset: strictly 3 members per team solving 10 algorithmic problems.',
  3, 3, 'Dec 16, 2026', 'Dec 17, 2026', 'Current CSE undergraduate students',
  ARRAY['Graph & DP Lead', 'Math & Geometry', 'Implementation']
),
(
  'comp_ctf_2026', 'club_cyber', 'Cyber Security Club',
  'CyberShield Campus CTF 2026', 'ctfSquad',
  'Jeopardy-style CTF covering Web, Crypto, Forensics, and Reverse Engineering.',
  2, 4, 'Dec 20, 2026', 'Dec 21, 2026', 'Open to all CSE students',
  ARRAY['Web Exploitation', 'Cryptography', 'Forensics / OSINT']
)
ON CONFLICT (id) DO NOTHING;

-- 4. SEED CENTRAL APPROVAL REQUESTS
INSERT INTO public.central_approvals (
  id, club_id, club_name, category, title, summary, submitted_by, status
) VALUES
(
  'apr_1', 'club_ai', 'Artificial Intelligence Club', 'Hackathon Proposal',
  'CSE National AI & Smart Campus Hackathon 2026',
  '24-hour inter-university hackathon (teams of 4-5). Requests Auditorium + Labs 501-502 and BDT 35,000 prize pool.',
  'Zarin Tasnim (GS · AI Club)', 'pending'
),
(
  'apr_2', 'club_programming', 'Programming Club', 'Budget Request',
  'ICPC Regional Sponsorship for Top 8 CSE Teams',
  'Registration fee sponsorship and team jerseys for 8 qualifying 3-member CSE teams.',
  'Tanvir Ahmed (GS · Programming Club)', 'pending'
)
ON CONFLICT (id) DO NOTHING;
