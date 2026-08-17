// lib/widgets/navbar.dart
// Sticky navigation bar with smooth scroll + mobile hamburger menu

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';

class NavBar extends StatefulWidget {
  final ScrollController scrollController;
  const NavBar({super.key, required this.scrollController});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  bool _isScrolled = false;
  bool _mobileMenuOpen = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled = widget.scrollController.offset > 60;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  // Scroll to a section using its GlobalKey
  void _scrollTo(GlobalKey key) {
    setState(() => _mobileMenuOpen = false);
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < kMobileBreakpoint;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: _isScrolled ? 16.0 : 0.0,
          sigmaY: _isScrolled ? 16.0 : 0.0,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: _isScrolled
                ? RadialGradient(
                    center: Alignment.topCenter,
                    radius: 5.0,
                    colors: [
                      const Color(0xFFC6B6F5).withValues(alpha: 0.12), // subtle purple glow
                      Colors.white.withValues(alpha: 0.08),
                      Colors.white.withValues(alpha: 0.03),
                      Colors.transparent, // smooth fade into the dark background
                    ],
                    stops: const [0.0, 0.3, 0.7, 1.0],
                  )
                : null,
            boxShadow: _isScrolled
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 30,
                      spreadRadius: 5,
                      offset: const Offset(0, 10),
                    )
                  ]
                : [],
            // No sharp border; we rely on the gradient and shadow for a smooth fade
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 60,
              vertical: 16,
            ),
            child: isMobile ? _buildMobileNav() : _buildDesktopNav(),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopNav() {
    return Row(
      children: [
        // Logo
        _buildLogo(),
        const Spacer(),
        // Nav links
        ..._navItems().map((item) => _NavLink(
              label: item['label']!,
              onTap: () => _scrollTo(item['key'] as GlobalKey),
            )),
        const SizedBox(width: 20),
        // Resume button
        _ResumeButton(onTap: () {}),
      ],
    );
  }

  Widget _buildMobileNav() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildLogo(),
            const Spacer(),
            IconButton(
              icon: Icon(
                _mobileMenuOpen ? Icons.close_rounded : Icons.menu_rounded,
                color: AppColors.primary,
                size: 28,
              ),
              onPressed: () => setState(() => _mobileMenuOpen = !_mobileMenuOpen),
            ),
          ],
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _mobileMenuOpen
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ..._navItems().map((item) => _MobileNavLink(
                      label: item['label']!,
                      onTap: () => _scrollTo(item['key'] as GlobalKey),
                    )),
                const SizedBox(height: 12),
                _ResumeButton(onTap: () {}),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return ShaderMask(
      shaderCallback: (bounds) =>
          AppColors.primaryGradient.createShader(bounds),
      child: Text(
        kName,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _navItems() => [
        {'label': 'Home',       'key': kHeroKey},
        {'label': 'About',      'key': kAboutKey},
        {'label': 'Skills',     'key': kSkillsKey},
        {'label': 'Projects',   'key': kProjectsKey},
        {'label': 'Experience', 'key': kExperienceKey},
        {'label': 'Contact',    'key': kContactKey},
      ];
}

// ── Desktop Nav Link ─────────────────────────────────────────────────────────
class _NavLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavLink({required this.label, required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _hovered ? AppColors.primary : AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

// ── Mobile Nav Link ──────────────────────────────────────────────────────────
class _MobileNavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _MobileNavLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

// ── Resume Button ─────────────────────────────────────────────────────────────
class _ResumeButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ResumeButton({required this.onTap});

  @override
  State<_ResumeButton> createState() => _ResumeButtonState();
}

class _ResumeButtonState extends State<_ResumeButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary, width: 1.5),
            color: _hovered ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
            boxShadow: _hovered
                ? [BoxShadow(color: AppColors.glowColor, blurRadius: 12)]
                : [],
          ),
          child: Text(
            'Resume',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
