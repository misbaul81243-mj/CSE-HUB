import 'package:material_ui/material_ui.dart';

import '../../models/resource_model.dart';

/// All six required learning resource categories.
const List<String> resourceCategories = [
  'All',
  'Programming',
  'Web Development',
  'Robotics',
  'Cyber Security',
  'Mathematics',
  'Artificial Intelligence',
];

/// Curated learning resources across all six CSE domains.
const List<ResourceModel> mockResources = [
  // Programming
  ResourceModel(
    id: 'res_prog_1',
    title: 'Competitive Programming Handbook & C++ STL Mastery',
    category: 'Programming',
    format: 'Interactive Guide',
    level: 'Intermediate',
    description:
        'Comprehensive departmental handbook covering sorting, binary search, graphs, trees, segment trees, and time-complexity heuristics with annotated C++ templates.',
    author: 'CSE Programming Club',
    duration: '6 hrs read',
    keyTopics: ['STL Containers', 'Graph BFS/DFS', 'Dynamic Programming', 'Greedy'],
    icon: Icons.terminal_rounded,
    accentColor: Color(0xFF2563EB),
    clubId: 'club_programming',
  ),
  ResourceModel(
    id: 'res_prog_2',
    title: 'Clean Dart & Flutter Mobile Architecture Playbook',
    category: 'Programming',
    format: 'Code Lab',
    level: 'Beginner',
    description:
        'Step-by-step introduction to Dart null-safety, Material 3 layouts, state management, and clean repository layering for Android apps.',
    author: 'CSE Mobile Guild',
    duration: '4 hrs lab',
    keyTopics: ['Dart 3', 'Widget Tree', 'ChangeNotifier', 'Navigation'],
    icon: Icons.phone_android_rounded,
    accentColor: Color(0xFF0284C7),
    clubId: 'club_programming',
  ),

  // Web Development
  ResourceModel(
    id: 'res_web_1',
    title: 'Modern Full-Stack Architecture: TypeScript, APIs & Auth',
    category: 'Web Development',
    format: 'Course Pack',
    level: 'Intermediate',
    description:
        'Build production-ready web services with RESTful design, JWT authentication, relational schema modeling, and responsive frontend accessibility.',
    author: 'Web Development Club',
    duration: '8 hrs track',
    keyTopics: ['REST APIs', 'TypeScript', 'PostgreSQL', 'JWT Auth'],
    icon: Icons.language_rounded,
    accentColor: Color(0xFF06B6D4),
    clubId: 'club_web',
  ),
  ResourceModel(
    id: 'res_web_2',
    title: 'UI/UX Design Systems & Responsive Grid Starter Kit',
    category: 'Web Development',
    format: 'Design Kit',
    level: 'Beginner',
    description:
        'Color hierarchy, typography scaling, dark-mode contrast ratios, and component documentation used across CSE student projects.',
    author: 'Lamia Chowdhury · Web Club',
    duration: '2.5 hrs read',
    keyTopics: ['Design Tokens', 'Color Contrast', 'Figma Handoff', 'Grid Systems'],
    icon: Icons.palette_rounded,
    accentColor: Color(0xFF0EA5E9),
    clubId: 'club_web',
  ),

  // Robotics
  ResourceModel(
    id: 'res_rob_1',
    title: 'ESP32 & Arduino Embedded Systems Lab Manual',
    category: 'Robotics',
    format: 'Lab Manual',
    level: 'Beginner',
    description:
        'Practical wiring diagrams, PWM motor control, ultrasonic & IR sensor arrays, and Wi-Fi telemetry fundamentals for Lab 108 projects.',
    author: 'CSE Robotics Club',
    duration: '5 hrs lab',
    keyTopics: ['GPIO & PWM', 'PID Control', 'I2C / SPI', 'ESP32 Telemetry'],
    icon: Icons.memory_rounded,
    accentColor: Color(0xFFEA580C),
    clubId: 'club_robotics',
  ),
  ResourceModel(
    id: 'res_rob_2',
    title: 'ROS2 Navigation, Kinematics & LiDAR Mapping Primer',
    category: 'Robotics',
    format: 'Workshop Deck',
    level: 'Advanced',
    description:
        'Simulate differential-drive rovers in Gazebo, publish sensor topics, and build SLAM maps for autonomous indoor navigation.',
    author: 'Shafiqur Rahman · Robotics Club',
    duration: '7 hrs track',
    keyTopics: ['ROS2 Nodes', 'URDF Models', 'SLAM', 'Path Planning'],
    icon: Icons.precision_manufacturing_rounded,
    accentColor: Color(0xFFF59E0B),
    clubId: 'club_robotics',
  ),

  // Cyber Security
  ResourceModel(
    id: 'res_sec_1',
    title: 'OWASP Top 10 & Secure Coding Reference for Students',
    category: 'Cyber Security',
    format: 'Security Guide',
    level: 'Intermediate',
    description:
        'Understand and defend against SQL injection, XSS, broken access control, and CSRF with before/after defensive code snippets.',
    author: 'CSE Cyber Security Club',
    duration: '4 hrs read',
    keyTopics: ['Input Validation', 'Auth Hardening', 'HTTPS/TLS', 'Threat Modeling'],
    icon: Icons.security_rounded,
    accentColor: Color(0xFF059669),
    clubId: 'club_cyber',
  ),
  ResourceModel(
    id: 'res_sec_2',
    title: 'CTF Starter Fieldbook: Linux, Wireshark & Crypto',
    category: 'Cyber Security',
    format: 'Practice Sheet',
    level: 'Beginner',
    description:
        'Essential command-line utilities, packet capture inspection workflows, and classical/modern cryptography notes for beginner CTF players.',
    author: 'Imran Hossain · CyberSec Club',
    duration: '3.5 hrs lab',
    keyTopics: ['Linux CLI', 'Packet Analysis', 'RSA Basics', 'Forensics'],
    icon: Icons.vpn_key_rounded,
    accentColor: Color(0xFF10B981),
    clubId: 'club_cyber',
  ),

  // Mathematics
  ResourceModel(
    id: 'res_math_1',
    title: 'Discrete Mathematics & Proof Techniques Compendium',
    category: 'Mathematics',
    format: 'Lecture Notes',
    level: 'Beginner',
    description:
        'Clear visual notes on propositional logic, induction, recurrence relations, modular arithmetic, and graph invariants tailored for CSE exams.',
    author: 'CSE Math Club',
    duration: '5 hrs read',
    keyTopics: ['Induction', 'Combinatorics', 'Graph Theory', 'Number Theory'],
    icon: Icons.functions_rounded,
    accentColor: Color(0xFF4F46E5),
    clubId: 'club_math',
  ),
  ResourceModel(
    id: 'res_math_2',
    title: 'Linear Algebra & Probability Intuition for Machine Learning',
    category: 'Mathematics',
    format: 'Study Pack',
    level: 'Intermediate',
    description:
        'Master matrix decompositions, eigenvalues, gradients, Bayes theorem, and maximum likelihood estimation with Python notebooks.',
    author: 'Humayra Aziz · Math Club',
    duration: '6 hrs track',
    keyTopics: ['SVD & Eigenvalues', 'Multivariate Calculus', 'Bayes Rule', 'Optimization'],
    icon: Icons.calculate_rounded,
    accentColor: Color(0xFF6366F1),
    clubId: 'club_math',
  ),

  // Artificial Intelligence
  ResourceModel(
    id: 'res_ai_1',
    title: 'Deep Learning & PyTorch Engineering Zero-to-Hero',
    category: 'Artificial Intelligence',
    format: 'Notebook Series',
    level: 'Intermediate',
    description:
        'Hands-on training loops, CNN image classifiers, regularization techniques, and experiment tracking built for the CSE AI Lab.',
    author: 'Artificial Intelligence Club',
    duration: '9 hrs track',
    keyTopics: ['PyTorch', 'Backpropagation', 'CNNs', 'Model Evaluation'],
    icon: Icons.psychology_rounded,
    accentColor: Color(0xFF7C3AED),
    clubId: 'club_ai',
  ),
  ResourceModel(
    id: 'res_ai_2',
    title: 'Transformers, Embeddings & Practical RAG Blueprint',
    category: 'Artificial Intelligence',
    format: 'Workshop Lab',
    level: 'Advanced',
    description:
        'Understand self-attention mechanics, vector search indexing, prompt evaluation, and lightweight inference for student research projects.',
    author: 'Zarin Tasnim · AI Club',
    duration: '5 hrs lab',
    keyTopics: ['Attention', 'Vector Search', 'Prompt Eval', 'Fine-Tuning'],
    icon: Icons.auto_awesome_rounded,
    accentColor: Color(0xFF9333EA),
    clubId: 'club_ai',
  ),
];
