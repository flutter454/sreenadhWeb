// lib/utils/constants.dart
// All strings, URLs, data lists used across the portfolio

import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../models/skill_model.dart';

// ── Personal Info ────────────────────────────────────────────────────────────
const String kName            = 'Sreenadh';
const String kRole            = 'Flutter Developer';
const String kTagline         = 'Building Beautiful & Scalable Flutter Applications';
const String kEmail           = 'ramagirisreenadh@gmail.com';
const String kLinkedInUrl     = 'www.linkedin.com/in/ramagiri-sreenadh-572b0632b/';
const String kGithubUrl       = 'https://github.com/sreenjpg';
const String kWhatsappUrl     = 'https://wa.me/916305717671';
const String kResumeAssetPath = 'assets/resume/Sreenadh_Resume.pdf';

// ── Hero typing texts ────────────────────────────────────────────────────────
const List<String> kTypingTexts = [
  'Flutter Developer',
  'Mobile App Developer',
  'UI/UX Enthusiast',
  'Open Source Contributor',
];

// ── About bio ────────────────────────────────────────────────────────────────
const String kAboutBio = '''
I'm a passionate Flutter Developer with hands-on experience building beautiful, 
high-performance mobile and web applications. I specialize in creating responsive, 
scalable apps with clean architecture using Flutter & Dart.

I thrive on translating complex requirements into elegant, user-friendly interfaces 
while maintaining best coding practices. I'm constantly learning and pushing boundaries 
to deliver production-quality software.
''';

const List<Map<String, dynamic>> kStrengths = [
  {
    'icon': Icons.code_rounded,
    'title': 'Clean Code',
    'desc': 'Writing maintainable, readable, well-structured code with proper architecture.',
  },
  {
    'icon': Icons.phone_android_rounded,
    'title': 'Responsive UI',
    'desc': 'Pixel-perfect UIs that look stunning on every screen size.',
  },
  {
    'icon': Icons.speed_rounded,
    'title': 'Performance',
    'desc': 'Optimized apps with smooth animations and fast load times.',
  },
  {
    'icon': Icons.group_rounded,
    'title': 'Team Player',
    'desc': 'Collaborative mindset with strong communication and Git workflow.',
  },
];

// ── Skills ───────────────────────────────────────────────────────────────────
const List<SkillModel> kSkills = [
  SkillModel(name: 'Flutter',       icon: Icons.flutter_dash,         iconColor: Color(0xFF54C5F8), level: 'Expert',       percentage: 0.95),
  SkillModel(name: 'Dart',          icon: Icons.code,                 iconColor: Color(0xFF00B4D8), level: 'Expert',       percentage: 0.95),
  SkillModel(name: 'Firebase',      icon: Icons.local_fire_department,iconColor: Color(0xFFFFCA28), level: 'Advanced',     percentage: 0.90),
  SkillModel(name: 'REST API',      icon: Icons.api,                  iconColor: Color(0xFF64FFDA), level: 'Advanced',     percentage: 0.90),
  SkillModel(name: 'Provider',      icon: Icons.layers_rounded,       iconColor: Color(0xFF7C3AED), level: 'Advanced',     percentage: 0.90),
  SkillModel(name: 'Supabase',      icon: Icons.storage_rounded,      iconColor: Color(0xFF3ECF8E), level: 'Intermediate', percentage: 0.85),
  SkillModel(name: 'Git',           icon: Icons.merge_type,           iconColor: Color(0xFFF97316), level: 'Advanced',     percentage: 0.85),
  SkillModel(name: 'GitHub',        icon: Icons.hub_rounded,          iconColor: Color(0xFFE2E8F0), level: 'Advanced',     percentage: 0.85),
  SkillModel(name: 'Google Maps',   icon: Icons.map_rounded,          iconColor: Color(0xFF4285F4), level: 'Intermediate', percentage: 0.75),
  SkillModel(name: 'SQLite',        icon: Icons.table_chart_rounded,  iconColor: Color(0xFF00B4D8), level: 'Intermediate', percentage: 0.75),
  SkillModel(name: 'Hive',          icon: Icons.inventory_2_rounded,  iconColor: Color(0xFFFBBF24), level: 'Intermediate', percentage: 0.75),
  SkillModel(name: 'Responsive UI', icon: Icons.devices_rounded,      iconColor: Color(0xFF00E5FF), level: 'Expert',       percentage: 0.93),
  SkillModel(name: 'MVC',           icon: Icons.architecture_rounded, iconColor: Color(0xFF64FFDA), level: 'Advanced',     percentage: 0.88),
];

// ── Projects ─────────────────────────────────────────────────────────────────
final List<ProjectModel> kProjects = [
  ProjectModel(
    title: 'Mana Gramam',
    description: 'A village community management app connecting local citizens with government services, local news, and emergency contacts in one place.',
    imagePath: 'assets/images/mana_gramam.png',
    technologies: ['Flutter', 'Dart', 'Firebase', 'Provider', 'Google Maps'],
    features: [
      'Community news feed',
      'Government services directory',
      'Emergency contacts',
      'Local events calendar',
      'Multi-language support',
    ],
    githubUrl: 'https://github.com/sreenadh/mana-gramam',    // TODO: replace
    liveDemoUrl: null,
  ),
  ProjectModel(
    title: 'Byto Driver',
    description: 'A feature-rich driver partner app for ride-hailing with real-time map navigation, earnings dashboard, and trip management system.',
    imagePath: 'assets/images/byto_driver.png',
    technologies: ['Flutter', 'Google Maps', 'Firebase', 'REST API', 'Provider'],
    features: [
      'Real-time GPS tracking',
      'Trip accept/reject flow',
      'Earnings & analytics',
      'In-app navigation',
      'Push notifications',
    ],
    githubUrl: 'https://github.com/sreenadh/byto-driver',   // TODO: replace
    liveDemoUrl: null,
  ),
  ProjectModel(
    title: 'ChatLoop',
    description: 'A real-time messaging app with end-to-end encryption, group chats, media sharing, and online presence indicators.',
    imagePath: 'assets/images/chatloop.png',
    technologies: ['Flutter', 'Firebase', 'Supabase', 'Hive', 'Provider'],
    features: [
      'Real-time messaging',
      'Group chat support',
      'Media sharing',
      'Online/offline status',
      'Local message caching',
    ],
    githubUrl: 'https://github.com/sreenadh/chatloop',       // TODO: replace
    liveDemoUrl: null,
  ),
  ProjectModel(
    title: 'Puzzle Game',
    description: 'An engaging sliding tile puzzle game with multiple difficulty levels, smooth animations, score tracking, and a leaderboard system.',
    imagePath: 'assets/images/puzzle_game.png',
    technologies: ['Flutter', 'Dart', 'Hive', 'SQLite'],
    features: [
      'Multiple difficulty levels',
      'Smooth tile animations',
      'High score tracking',
      'Timer & move counter',
      'Haptic feedback',
    ],
    githubUrl: 'https://github.com/sreenadh/puzzle-game',    // TODO: replace
    liveDemoUrl: null,
  ),
];

// ── Experience ───────────────────────────────────────────────────────────────
// Ordered newest-first so the timeline renders latest at the top.
const List<Map<String, dynamic>> kExperience = [
  {
    'role': 'Flutter Developer Intern',
    'company': 'Bytto Transport Pvt. Ltd.',
    'duration': 'Jul 2026 – Present',
    'type': 'Internship',
    'isCurrent': true,
    'description': [
      'Developing production Flutter applications.',
      'Building Driver and Customer applications.',
      'Integrating REST APIs.',
      'Using Provider for state management.',
      'Working with clean architecture.',
      'Optimizing app performance.',
      'Collaborating with backend developers.',
    ],
  },
  {
    'role': 'Flutter Developer Intern',
    'company': 'KRMR Solutions Pvt. Ltd.',
    'duration': 'Apr 2025 – Jul 2025',
    'type': 'Internship',
    'isCurrent': false,
    'description': [
      'Developed Flutter mobile applications.',
      'Integrated Firebase services.',
      'Consumed REST APIs.',
      'Built responsive UI.',
      'Fixed bugs and improved app performance.',
      'Worked closely with senior developers.',
    ],
  },
];

// ── Responsive Breakpoints ───────────────────────────────────────────────────
const double kMobileBreakpoint  = 768.0;
const double kTabletBreakpoint  = 1100.0;
const double kDesktopBreakpoint = 1400.0;

// ── Section Keys (for smooth scroll) ────────────────────────────────────────
final GlobalKey kHeroKey      = GlobalKey();
final GlobalKey kAboutKey     = GlobalKey();
final GlobalKey kSkillsKey    = GlobalKey();
final GlobalKey kProjectsKey  = GlobalKey();
final GlobalKey kExperienceKey= GlobalKey();
final GlobalKey kContactKey   = GlobalKey();
