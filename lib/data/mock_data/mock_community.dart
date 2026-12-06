import '../../models/community_post_model.dart';

/// Realistic student discussions, project showcases, and team formation ideas.
const List<CommunityPost> mockCommunityPosts = [
  CommunityPost(
    id: 'post_1',
    authorName: 'Zarin Tasnim',
    authorBatch: 'Batch 20',
    authorRole: 'AI Club President',
    type: CommunityPostType.teamIdea,
    title: 'Looking for 2 Flutter & Backend Teammates — National Smart Campus Hackathon',
    content:
        'We are building an AI-assisted accessibility navigator for visually impaired students on campus using computer vision + voice prompts. Looking for one Flutter mobile dev and one Firebase/Node.js backend teammate!',
    tags: ['Hackathon', 'Flutter', 'Computer Vision', 'Team Up'],
    timeAgo: '35m ago',
    likes: 28,
    isLiked: true,
    lookingForRoles: ['Flutter UI Developer', 'Backend & API Engineer'],
    comments: [
      PostComment(
        id: 'cm_1',
        authorName: 'Farhan Kabir',
        authorBatch: 'Batch 22',
        content:
            'This idea has huge impact! I have experience with Flutter state management and Firebase Auth. Count me in for a quick sync tomorrow.',
        timeAgo: '20m ago',
      ),
      PostComment(
        id: 'cm_2',
        authorName: 'Lamia Chowdhury',
        authorBatch: 'Batch 21',
        content:
            'Happy to help review the voice-first UX flows if you need design feedback!',
        timeAgo: '11m ago',
      ),
    ],
  ),
  CommunityPost(
    id: 'post_2',
    authorName: 'Tanvir Ahmed',
    authorBatch: 'Batch 20',
    authorRole: 'Programming Club',
    type: CommunityPostType.discussion,
    title: 'Best roadmap to go from 1200 to 1600 rating before ICPC Regionals?',
    content:
        'For everyone preparing for the Winter Selection Contest: focus 60% on upsolving problems just +200 above your rating, practice greedy + binary search on answer, and drill classic tree DP patterns. Drop your favorite practice sheets below!',
    tags: ['ICPC', 'Algorithms', 'Study Plan'],
    timeAgo: '3h ago',
    likes: 42,
    isLiked: false,
    comments: [
      PostComment(
        id: 'cm_3',
        authorName: 'Nusrat Jahan',
        authorBatch: 'Batch 21',
        content:
            'CSES Problem Set Graph & DP sections are absolute gold. Solving 2 problems daily with a teammate helped me the most.',
        timeAgo: '2h ago',
      ),
    ],
  ),
  CommunityPost(
    id: 'post_3',
    authorName: 'Shafiqur Rahman',
    authorBatch: 'Batch 20',
    authorRole: 'Robotics Club',
    type: CommunityPostType.project,
    title: 'Open-Source ESP32 Smart Lab Attendance & Power Monitor Prototype',
    content:
        'Our Robotics & IoT squad just finished version 1 of an RFID + ESP32 attendance logger that also tracks idle PC power consumption in Lab 108. Would love feedback on the MQTT dashboard latency!',
    tags: ['ESP32', 'IoT', 'Hardware', 'Open Source'],
    timeAgo: '7h ago',
    likes: 36,
    isLiked: false,
    comments: [
      PostComment(
        id: 'cm_4',
        authorName: 'Mehedi Hasan',
        authorBatch: 'Batch 20',
        content:
            'Super clean hardware enclosure! If you expose a WebSocket endpoint, our Web Dev Club can help wire a live status widget.',
        timeAgo: '5h ago',
      ),
    ],
  ),
  CommunityPost(
    id: 'post_4',
    authorName: 'Imran Hossain',
    authorBatch: 'Batch 20',
    authorRole: 'Cyber Security Club',
    type: CommunityPostType.teamIdea,
    title: 'Forming a 4-Member Beginner CTF Squad for CyberShield 2026',
    content:
        'Never played a Capture The Flag before? No worries! We are pairing 2 experienced mentors with 2 Batch 23/24 students to tackle Web, OSINT, and Crypto together this week.',
    tags: ['CTF', 'Beginner Friendly', 'CyberSec'],
    timeAgo: '1d ago',
    likes: 31,
    isLiked: true,
    lookingForRoles: ['Web Explorer', 'OSINT & Forensics'],
    comments: [
      PostComment(
        id: 'cm_5',
        authorName: 'Raisa Rahman',
        authorBatch: 'Batch 22',
        content:
            'Awesome initiative! I can share my Linux forensics starter toolkit with the new members.',
        timeAgo: '19h ago',
      ),
    ],
  ),
  CommunityPost(
    id: 'post_5',
    authorName: 'Humayra Aziz',
    authorBatch: 'Batch 21',
    authorRole: 'Math Club',
    type: CommunityPostType.project,
    title: 'Interactive Visualizer for Dijkstra, A* & Graph Eigenvalues',
    content:
        'Built an interactive visual study companion for CSE-2104 Algorithms & Linear Algebra students so everyone can step through heuristic pathfinding and matrix transformations frame by frame.',
    tags: ['Mathematics', 'Visualization', 'Graphs'],
    timeAgo: '2d ago',
    likes: 54,
    isLiked: false,
    comments: [
      PostComment(
        id: 'cm_6',
        authorName: 'Arafat Rahman',
        authorBatch: 'Batch 22',
        content:
            'Tried the A* heuristic slider during exam prep — made admissibility crystal clear!',
        timeAgo: '1d ago',
      ),
    ],
  ),
];
