// lib/screens/home_screen.dart
// Main scrollable page that composes all sections with the sticky navbar

import 'package:flutter/material.dart';
import '../widgets/navbar.dart';
import '../widgets/hero_section.dart';
import '../widgets/about_section.dart';
import '../widgets/skills_section.dart';
import '../widgets/projects_section.dart';
import '../widgets/experience_section.dart';
import '../widgets/contact_section.dart';
import '../widgets/footer.dart';
import '../widgets/background_layer.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scrolls smoothly to the contact section
  void _scrollToContact() {
    final ctx = kContactKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Premium background layer (covers entire page) ──────────
          const BackgroundLayer(),
          // ── Scrollable content ───────────────────────────────────────────
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // Top padding for fixed navbar height
                const SizedBox(height: 80),

                // 1. Hero
                HeroSection(onContactTap: _scrollToContact),

                // 2. About
                const AboutSection(),

                // 3. Skills
                const SkillsSection(),

                // 4. Projects
                const ProjectsSection(),

                // 5. Experience
                const ExperienceSection(),

                // 6. Contact
                const ContactSection(),

                // 7. Footer
                FooterWidget(scrollController: _scrollController),
              ],
            ),
          ),

          // ── Sticky Navbar (overlaid) ─────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(scrollController: _scrollController),
          ),
        ],
      ),
    );
  }
}
