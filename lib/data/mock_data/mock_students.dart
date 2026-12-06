import 'package:material_ui/material_ui.dart';

import '../../models/achievement_model.dart';
import '../../models/student_model.dart';

/// Default sample student for immediate demo sign-in and realistic preview.
const StudentModel defaultStudent = StudentModel(
  id: 'stu_cse_2204015',
  name: 'Arafat Rahman',
  studentId: 'CSE-2204015',
  email: 'arafat.rahman@cse.univ.edu',
  department: 'Computer Science & Engineering',
  batch: 'Batch 22',
  session: '2022–2023',
  bio:
      'Passionate about competitive programming, Flutter mobile engineering, and applied machine learning. Always ready for hackathons!',
  avatarInitials: 'AR',
  interestedClubIds: [
    'club_programming',
    'club_ai',
    'club_web',
    'club_cyber',
  ],
  joinedClubIds: [
    'club_programming',
    'club_ai',
    'club_web',
  ],
  registeredEventIds: [
    'evt_icpc_mock',
    'evt_flutter_bootcamp',
    'evt_llm_workshop',
  ],
  participatedEventIds: [
    'evt_past_codefest',
    'evt_past_web_sprint',
    'evt_past_ctf_intro',
    'evt_past_ai_summit',
  ],
  semester: '6th Semester',
  cgpa: 3.84,
);

/// Realistic sample student achievements.
const List<AchievementModel> mockAchievements = [
  AchievementModel(
    id: 'ach_1',
    title: '1st Runner-Up — Intra-CSE CodeFest 2026',
    organization: 'Programming Club, Dept. of CSE',
    date: 'October 2026',
    tier: 'Gold Honor',
    description:
        'Solved 7 of 9 algorithmic problems under a 4-hour ICPC ruleset among 64 departmental teams.',
    icon: Icons.emoji_events_rounded,
    color: Color(0xFFF59E0B),
    points: 250,
  ),
  AchievementModel(
    id: 'ach_2',
    title: 'Best Mobile Architecture Award',
    organization: 'Web Development Club',
    date: 'August 2026',
    tier: 'Distinction',
    description:
        'Built a campus transit companion prototype with clean state architecture during the 24-hour App & Web Sprint.',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFF06B6D4),
    points: 180,
  ),
  AchievementModel(
    id: 'ach_3',
    title: 'Top 10 Defender — Campus CTF Qualifiers',
    organization: 'Cyber Security Club',
    date: 'June 2026',
    tier: 'Merit',
    description:
        'Captured 14 flags across web exploitation, cryptography, and Linux forensics categories.',
    icon: Icons.shield_rounded,
    color: Color(0xFF7C3AED),
    points: 150,
  ),
  AchievementModel(
    id: 'ach_4',
    title: 'Research Poster Spotlight — Vision AI Lab',
    organization: 'Artificial Intelligence Club',
    date: 'April 2026',
    tier: 'Recognition',
    description:
        'Presented lightweight edge-device CNN quantization techniques for campus smart attendance systems.',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF3B82F6),
    points: 140,
  ),
  AchievementModel(
    id: 'ach_5',
    title: 'Active Community Mentor Badge',
    organization: 'CSE HUB Student Council',
    date: 'March 2026',
    tier: 'Community',
    description:
        'Guided 1st-year CSE students through weekly data structures labs and Git version control sessions.',
    icon: Icons.volunteer_activism_rounded,
    color: Color(0xFF10B981),
    points: 120,
  ),
];

/// Realistic sample verifiable certificates.
const List<CertificateModel> mockCertificates = [
  CertificateModel(
    id: 'cert_1',
    title: 'Full-Stack Web & REST API Engineering',
    issuedBy: 'CSE Web Development Club',
    issueDate: 'September 18, 2026',
    credentialId: 'CSEHUB-WEB-2026-0419',
    skills: ['TypeScript', 'Node.js', 'REST APIs', 'UI Architecture'],
    accentColor: Color(0xFF06B6D4),
  ),
  CertificateModel(
    id: 'cert_2',
    title: 'Competitive Algorithms & Graph Theory Bootcamp',
    issuedBy: 'CSE Programming Club',
    issueDate: 'July 25, 2026',
    credentialId: 'CSEHUB-CP-2026-0182',
    skills: ['Dynamic Programming', 'Graphs', 'Segment Trees', 'C++'],
    accentColor: Color(0xFF3B82F6),
  ),
  CertificateModel(
    id: 'cert_3',
    title: 'Applied Deep Learning & Transformer Foundations',
    issuedBy: 'CSE Artificial Intelligence Club',
    issueDate: 'May 12, 2026',
    credentialId: 'CSEHUB-AI-2026-0307',
    skills: ['PyTorch', 'Transformers', 'Model Evaluation', 'Python'],
    accentColor: Color(0xFF8B5CF6),
  ),
  CertificateModel(
    id: 'cert_4',
    title: 'Ethical Hacking & Network Security Essentials',
    issuedBy: 'CSE Cyber Security Club',
    issueDate: 'February 28, 2026',
    credentialId: 'CSEHUB-SEC-2026-0094',
    skills: ['OWASP Top 10', 'Wireshark', 'Linux Hardening', 'Cryptography'],
    accentColor: Color(0xFF10B981),
  ),
];
