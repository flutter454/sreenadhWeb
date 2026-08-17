// lib/widgets/hero_section.dart
// Hero section with profile image, animated typing text, CTA buttons, social icons

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/url_launcher_service.dart';
import '../utils/download_helper.dart';
import 'scroll_reveal.dart';

class HeroSection extends StatefulWidget {
  final VoidCallback onContactTap;
  const HeroSection({super.key, required this.onContactTap});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  // ── Typing animation state ───────────────────────────────────────────────
  int _currentTextIndex = 0;
  String _displayedText = '';
  bool _isDeleting = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    _typingTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      final target = kTypingTexts[_currentTextIndex];
      setState(() {
        if (!_isDeleting) {
          if (_displayedText.length < target.length) {
            _displayedText = target.substring(0, _displayedText.length + 1);
          } else {
            // Pause before deleting
            _typingTimer?.cancel();
            Future.delayed(const Duration(milliseconds: 1000), () {
              _isDeleting = true;
              _startTyping();
            });
          }
        } else {
          if (_displayedText.isNotEmpty) {
            _displayedText =
                _displayedText.substring(0, _displayedText.length - 1);
          } else {
            _isDeleting = false;
            _currentTextIndex =
                (_currentTextIndex + 1) % kTypingTexts.length;
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < kMobileBreakpoint;
    final isTablet = size.width < kTabletBreakpoint;

    return Container(
      key: kHeroKey,
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: isMobile ? size.height * 0.65 : size.height - 100,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF05030B),
            Color(0xFF080511),
            Color(0xFF040209),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Background decorative circles/glows
          ..._buildBgDecorations(size, isMobile, isTablet),
          // Main content
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 24 : (isTablet ? 40 : 80),
                vertical: isMobile ? 40 : (isTablet ? 60 : 70),
              ),
              child: isMobile
                  ? _buildMobileLayout()
                  : _buildDesktopLayout(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Desktop layout ────────────────────────────────────────────────────────
  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // LEFT (30%)
        Expanded(
          flex: 3,
          child: _buildLeftColumn(),
        ),
        // CENTER (40%)
        Expanded(
          flex: 4,
          child: _buildCenterColumn(),
        ),
        // RIGHT (30%)
        Expanded(
          flex: 3,
          child: _buildRightColumn(),
        ),
      ],
    );
  }

  // ── Left Column (Desktop) ──────────────────────────────────────────────────
  Widget _buildLeftColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Greeting
        ScrollReveal(
          child: Text(
            "Hello, I'm",
            style: GoogleFonts.poppins(
              fontSize: 20,
              color: AppColors.accent,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Name
        ScrollReveal(
          child: ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.primaryGradient.createShader(bounds),
            child: Text(
              kName,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 50,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -1,
                height: 1.1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        // Social icons vertically aligned
        _SocialColumn(),
      ],
    );
  }

  // ── Center Column (Desktop) ────────────────────────────────────────────────
  Widget _buildCenterColumn() {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < kMobileBreakpoint;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.translate(
          offset: const Offset(0, 40), // slightly overlap the bottom
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Shadow base under the image
              Positioned(
                bottom: 10,
                child: Container(
                  width: isMobile ? 220 : 280,
                  height: 15,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.6),
                        blurRadius: 25,
                        spreadRadius: 10,
                      ),
                    ],
                    borderRadius: const BorderRadius.all(Radius.elliptical(140, 7)),
                  ),
                ),
              ),
              _buildProfileImage(),
            ],
          ),
        ),
      ],
    );
  }

  // ── Right Column (Desktop) ─────────────────────────────────────────────────
  Widget _buildRightColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Animated designation
        ScrollReveal(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  _displayedText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              _BlinkingCursor(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Decorative tagline text
        ScrollReveal(
          child: _FloatingText(
            child: Text(
              kTagline,
              textAlign: TextAlign.end,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        // CTA buttons aligned bottom-right
        Wrap(
          spacing: 16,
          runSpacing: 14,
          alignment: WrapAlignment.end,
          children: [
            _HeroPrimaryButton(
              label: 'Download Resume',
              icon: Icons.download_rounded,
              onTap: () => downloadResume(context),
            ),
            _HeroOutlineButton(
              label: 'Contact Me',
              icon: Icons.mail_outline_rounded,
              onTap: widget.onContactTap,
            ),
          ],
        ),
      ],
    );
  }

  // ── Mobile layout ─────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Profile Image (centered)
        Transform.translate(
          offset: const Offset(0, 10),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 5,
                child: Container(
                  width: 160,
                  height: 10,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 15,
                        spreadRadius: 5,
                      ),
                    ],
                    borderRadius: const BorderRadius.all(Radius.elliptical(80, 5)),
                  ),
                ),
              ),
              _buildProfileImage(),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Greeting
        ScrollReveal(
          child: Text(
            "Hello, I'm",
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: AppColors.accent,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Name
        ScrollReveal(
          child: ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.primaryGradient.createShader(bounds),
            child: Text(
              kName,
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -1,
                height: 1.1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Social Row (horizontal on mobile)
        Center(child: _SocialRow()),
        const SizedBox(height: 24),
        // Animated designation
        ScrollReveal(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _displayedText,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              _BlinkingCursor(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Tagline
        ScrollReveal(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _FloatingText(
              child: Text(
                kTagline,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Buttons
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 14,
          children: [
            _HeroPrimaryButton(
              label: 'Download Resume',
              icon: Icons.download_rounded,
              onTap: () => downloadResume(context),
            ),
            _HeroOutlineButton(
              label: 'Contact Me',
              icon: Icons.mail_outline_rounded,
              onTap: widget.onContactTap,
            ),
          ],
        ),
      ],
    );
  }

  // ── Profile Image ─────────────────────────────────────────────────────────
  Widget _buildProfileImage() {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < kMobileBreakpoint;
    final isTablet = size.width < kTabletBreakpoint;
    final imgSize = isMobile ? 440.0 : (isTablet ? 510.0 : 600.0);

    return ScrollReveal(
      child: Image.asset(
        'assets/images/sreenadh_nobg.png',
        width: imgSize,
        height: imgSize,
        fit: BoxFit.contain,
      ),
    );
  }

  // ── Background decorations ────────────────────────────────────────────────
  List<Widget> _buildBgDecorations(Size size, bool isMobile, bool isTablet) {
    final double centerGlowSize = isMobile ? 150 : 260;

    return [
      // Top-left small glow
      Positioned(
        top: -75,
        left: -75,
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFB79CFF).withValues(alpha: 0.08),
                const Color(0xFFB79CFF).withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
      // Center glow behind image — subtle and elegant
      Positioned(
        top: isMobile ? size.height * 0.15 : (size.height - centerGlowSize) / 2,
        left: (size.width - centerGlowSize) / 2,
        child: Container(
          width: centerGlowSize,
          height: centerGlowSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFB79CFF).withValues(alpha: 0.20),
                const Color(0xFFB79CFF).withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
      // Bottom-right small glow
      Positioned(
        bottom: -90,
        right: -90,
        child: Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFB79CFF).withValues(alpha: 0.06),
                const Color(0xFFB79CFF).withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

// ── Blinking cursor ────────────────────────────────────────────────────────
class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _ctrl,
      child: Text(
        '|',
        style: GoogleFonts.spaceGrotesk(
          fontSize: 28,
          color: AppColors.accent,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}

// ── Primary CTA button ────────────────────────────────────────────────────
class _HeroPrimaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HeroPrimaryButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  State<_HeroPrimaryButton> createState() => _HeroPrimaryButtonState();
}

class _HeroPrimaryButtonState extends State<_HeroPrimaryButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary
                      .withValues(alpha: _hovered ? 0.5 : 0.25),
                  blurRadius: _hovered ? 24 : 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 18, color: AppColors.background),
                const SizedBox(width: 10),
                Text(
                  widget.label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.background,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Outline CTA button ────────────────────────────────────────────────────
class _HeroOutlineButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HeroOutlineButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  State<_HeroOutlineButton> createState() => _HeroOutlineButtonState();
}

class _HeroOutlineButtonState extends State<_HeroOutlineButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _hovered ? AppColors.accent : AppColors.borderColor,
                width: 1.5,
              ),
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.08)
                  : Colors.transparent,
            ),
            transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon,
                    size: 18,
                    color: _hovered ? AppColors.accent : AppColors.textSecondary),
                const SizedBox(width: 10),
                Text(
                  widget.label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color:
                        _hovered ? AppColors.accent : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Social Icons Row ────────────────────────────────────────────────────────
class _SocialRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SocialIcon(
          icon: Icons.code,
          color: AppColors.githubColor,
          tooltip: 'GitHub',
          url: kGithubUrl,
        ),
        const SizedBox(width: 16),
        _SocialIcon(
          icon: Icons.work_outline_rounded,
          color: AppColors.linkedinColor,
          tooltip: 'LinkedIn',
          url: kLinkedInUrl,
        ),
        const SizedBox(width: 16),
        _SocialIcon(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppColors.whatsappColor,
          tooltip: 'WhatsApp',
          url: kWhatsappUrl,
        ),
        const SizedBox(width: 16),
        _SocialIcon(
          icon: Icons.mail_outline_rounded,
          color: AppColors.emailColor,
          tooltip: 'Email',
          url: 'mailto:$kEmail',
        ),
      ],
    );
  }
}

// ── Social Icons Column (Vertical) ──────────────────────────────────────────
class _SocialColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _SocialIcon(
          icon: Icons.code,
          color: AppColors.githubColor,
          tooltip: 'GitHub',
          url: kGithubUrl,
        ),
        const SizedBox(height: 16),
        _SocialIcon(
          icon: Icons.work_outline_rounded,
          color: AppColors.linkedinColor,
          tooltip: 'LinkedIn',
          url: kLinkedInUrl,
        ),
        const SizedBox(height: 16),
        _SocialIcon(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppColors.whatsappColor,
          tooltip: 'WhatsApp',
          url: kWhatsappUrl,
        ),
        const SizedBox(height: 16),
        _SocialIcon(
          icon: Icons.mail_outline_rounded,
          color: AppColors.emailColor,
          tooltip: 'Email',
          url: 'mailto:$kEmail',
        ),
      ],
    );
  }
}

class _SocialIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final String url;
  const _SocialIcon(
      {required this.icon,
      required this.color,
      required this.tooltip,
      required this.url});

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      child: Tooltip(
        message: widget.tooltip,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: () => UrlLauncherService.openUrl(context, widget.url),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _hovered ? widget.color : AppColors.borderColor,
                  width: 1.5,
                ),
                color: _hovered
                    ? widget.color.withValues(alpha: 0.15)
                    : Colors.transparent,
                boxShadow: _hovered
                    ? [BoxShadow(color: widget.color.withValues(alpha: 0.3), blurRadius: 12)]
                    : [],
              ),
              child: Icon(widget.icon,
                  size: 20, color: _hovered ? widget.color : AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Continuous floating animation for tagline text ─────────────────────────
class _FloatingText extends StatefulWidget {
  final Widget child;
  const _FloatingText({required this.child});

  @override
  State<_FloatingText> createState() => _FloatingTextState();
}

class _FloatingTextState extends State<_FloatingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _translateAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 14000),
    )..repeat(reverse: true);

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _translateAnim = Tween<double>(begin: 0.0, end: -3.0).animate(curved);
    _opacityAnim = Tween<double>(begin: 0.90, end: 1.0).animate(curved);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _translateAnim.value),
          child: Opacity(
            opacity: _opacityAnim.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

