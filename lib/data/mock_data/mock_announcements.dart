import 'package:material_ui/material_ui.dart';

import '../../models/announcement_model.dart';
import '../../models/notification_model.dart';

/// Latest department-wide notices shown on the Home Dashboard.
const List<DepartmentAnnouncement> mockDepartmentAnnouncements = [
  DepartmentAnnouncement(
    id: 'ann_1',
    title: 'Fall 2026 Lab Project Showcase Schedule Published',
    summary:
        'All Batch 21 & 22 course project demos will be held on Dec 22 in CSE Building Floors 3–5.',
    details:
        'Students enrolled in Software Engineering, Microprocessors, and Artificial Intelligence Labs must submit their project abstract and Git repository link by Dec 19 at 5:00 PM. Poster boards and lab projectors will be assigned room-by-room on the department notice board.',
    category: 'Academic',
    date: 'Today · 10:30 AM',
    author: 'Office of the Chair, Dept. of CSE',
    accentColor: Color(0xFF2563EB),
    isUrgent: true,
  ),
  DepartmentAnnouncement(
    id: 'ann_2',
    title: 'CSE Research Grant Applications Open for Undergraduates',
    summary:
        'Funding up to BDT 40,000 per student team for AI, IoT, Robotics, and Cybersecurity thesis prototypes.',
    details:
        'Undergraduate teams of 2 to 4 students supervised by a CSE faculty member may submit a 3-page proposal covering problem statement, methodology, and hardware/compute budget. Selected projects will be showcased at the Annual CSE Innovation Expo.',
    category: 'Research',
    date: 'Yesterday',
    author: 'CSE Research & Innovation Cell',
    accentColor: Color(0xFF7C3AED),
  ),
  DepartmentAnnouncement(
    id: 'ann_3',
    title: 'Extended Lab Hours for ICPC & Hackathon Teams',
    summary:
        'Labs 301, 302, and AI Lab 501 will remain open until 8:30 PM throughout December.',
    details:
        'Students preparing for the Winter ICPC Selection Contest, CyberShield CTF, or DevSprint may reserve evening workstations using their valid CSE Student ID card at the Lab Coordinator desk.',
    category: 'Facility',
    date: 'Dec 04, 2026',
    author: 'CSE Lab Administration',
    accentColor: Color(0xFF06B6D4),
  ),
];

/// Recent departmental & personal activity timeline for Home Dashboard.
const List<RecentActivityModel> mockRecentActivities = [
  RecentActivityModel(
    id: 'act_1',
    title: 'Registered for AI Agents & RAG Workshop',
    subtitle: 'Artificial Intelligence Club · Dec 12 at Lab 501',
    timestamp: '1h ago',
    icon: Icons.event_available_rounded,
    color: Color(0xFF7C3AED),
    targetEventId: 'evt_llm_workshop',
  ),
  RecentActivityModel(
    id: 'act_2',
    title: 'New ICPC Practice Sheet Posted',
    subtitle: 'Programming Club uploaded 60 Dynamic Programming drills',
    timestamp: '3h ago',
    icon: Icons.terminal_rounded,
    color: Color(0xFF2563EB),
    targetClubId: 'club_programming',
  ),
  RecentActivityModel(
    id: 'act_3',
    title: 'ESP32 Sensor Kits Ready in Lab 108',
    subtitle: 'Robotics Club opened hardware checkouts for Batch 22–24',
    timestamp: 'Yesterday',
    icon: Icons.precision_manufacturing_rounded,
    color: Color(0xFFEA580C),
    targetClubId: 'club_robotics',
  ),
  RecentActivityModel(
    id: 'act_4',
    title: 'Winter Futsal Cup Fixtures Announced',
    subtitle: 'Cultural & Sports Club · 8 batch squads competing',
    timestamp: '2d ago',
    icon: Icons.sports_soccer_rounded,
    color: Color(0xFFDB2777),
    targetEventId: 'evt_futsal_cup',
  ),
];

/// Realistic in-app notifications.
const List<AppNotification> mockNotifications = [
  AppNotification(
    id: 'notif_1',
    title: 'Workshop Reminder: AI Agents & RAG',
    body:
        'Your registered workshop starts in Lab 501 on Dec 12 at 3:00 PM. Bring a laptop with Python 3.11+ installed.',
    timeAgo: '25m ago',
    kind: NotificationKind.event,
    isRead: false,
    icon: Icons.psychology_rounded,
    accentColor: Color(0xFF7C3AED),
    targetEventId: 'evt_llm_workshop',
  ),
  AppNotification(
    id: 'notif_2',
    title: 'Urgent Notice: Fall Lab Project Showcase',
    body:
        'Dept. of CSE published room allocations and abstract submission deadlines for Dec 22 demos.',
    timeAgo: '2h ago',
    kind: NotificationKind.announcement,
    isRead: false,
    icon: Icons.campaign_rounded,
    accentColor: Color(0xFF2563EB),
  ),
  AppNotification(
    id: 'notif_3',
    title: 'Programming Club Posted a Pinned Update',
    body:
        'ICPC Winter Selection Contest registration closes Dec 17. Verify your 3-member team roster.',
    timeAgo: '4h ago',
    kind: NotificationKind.club,
    isRead: false,
    icon: Icons.terminal_rounded,
    accentColor: Color(0xFF06B6D4),
    targetClubId: 'club_programming',
  ),
  AppNotification(
    id: 'notif_4',
    title: 'New Comment on Hackathon Team Post',
    body:
        'Farhan Kabir replied to the Smart Campus Hackathon team recruitment thread.',
    timeAgo: '6h ago',
    kind: NotificationKind.community,
    isRead: true,
    icon: Icons.forum_rounded,
    accentColor: Color(0xFF10B981),
  ),
  AppNotification(
    id: 'notif_5',
    title: 'Certificate Verified & Added to Profile',
    body:
        'Your "Full-Stack Web & REST API Engineering" certificate is now viewable in Achievements.',
    timeAgo: '2d ago',
    kind: NotificationKind.achievement,
    isRead: true,
    icon: Icons.workspace_premium_rounded,
    accentColor: Color(0xFFF59E0B),
  ),
];
