// lib/widgets/about_section.dart
// Premium Apple/Framer-style About section with cinematic staggered reveal
// and subtle parallax scrolling effect.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/download_helper.dart';
import 'scroll_reveal.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// About Section Widget
// ═══════════════════════════════════════════════════════════════════════════════
class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  // ── Typing animation state ───────────────────────────────────────────────
  static const String _fullText = 'Creativity\nIs My Passion';
  String _displayedText = '';
  bool _isDeleting = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    final int typingSpeed = _isDeleting ? 38 : 60;
    _typingTimer = Timer.periodic(Duration(milliseconds: typingSpeed), (_) {
      setState(() {
        if (!_isDeleting) {
          // ── Typing forward ──
          if (_displayedText.length < _fullText.length) {
            _displayedText =
                _fullText.substring(0, _displayedText.length + 1);
          } else {
            // Finished typing — pause before deleting
            _typingTimer?.cancel();
            Future.delayed(const Duration(milliseconds: 1000), () {
              if (!mounted) return;
              _isDeleting = true;
              _startTyping();
            });
          }
        } else {
          // ── Deleting backward ──
          if (_displayedText.isNotEmpty) {
            _displayedText =
                _displayedText.substring(0, _displayedText.length - 1);
          } else {
            // Finished deleting — pause before retyping
            _typingTimer?.cancel();
            Future.delayed(const Duration(milliseconds: 350), () {
              if (!mounted) return;
              _isDeleting = false;
              _startTyping();
            });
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
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < kMobileBreakpoint;
    final isTablet = width < kTabletBreakpoint;

    return Container(
      key: kAboutKey,
      width: double.infinity,
      color: const Color(0xFF07040F),
      padding: EdgeInsets.only(
        left: isMobile ? 24 : (isTablet ? 40 : 100),
        right: isMobile ? 24 : (isTablet ? 40 : 100),
        top: isMobile ? 80 : 120,
        bottom: 0,
      ),
      child: isMobile
          ? _buildMobileLayout()
          : (isTablet ? _buildTabletLayout() : _buildDesktopLayout()),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Layout Builders
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 5,
          child: _buildAnimatedImage(),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 5,
          child: _buildAnimatedContent(isMobile: false, isTablet: false),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(child: _buildAnimatedImage(isTablet: true)),
        const SizedBox(height: 60),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _buildAnimatedContent(isMobile: false, isTablet: true),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(child: _buildAnimatedImage(isMobile: true)),
        const SizedBox(height: 40),
        _buildAnimatedContent(isMobile: true, isTablet: false),
        const SizedBox(height: 60),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Animated Image (Step 2) + Glow (Step 1) + Parallax
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildAnimatedImage({bool isMobile = false, bool isTablet = false}) {
    final double imageHeight = isMobile ? 360 : (isTablet ? 480 : 580);

    return ScrollReveal(
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // ── Glow blobs (Step 1) with deeper parallax ──
          Positioned(
            bottom: isMobile ? 40 : 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Blob 1
                Container(
                  width: isMobile ? 220 : 380,
                  height: isMobile ? 220 : 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF8B5CF6).withValues(alpha: 0.22),
                        const Color(0xFF8B5CF6).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                // Blob 2 (offset for natural editorial shape)
                Transform.translate(
                  offset: const Offset(40, -40),
                  child: Container(
                    width: isMobile ? 180 : 320,
                    height: isMobile ? 180 : 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFA855F7).withValues(alpha: 0.18),
                          const Color(0xFFA855F7).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Profile Image ──
          Transform.translate(
            offset: Offset(0, isMobile ? 20 : 50),
            child: Image.asset(
              'assets/images/sreenadh_nobg.png',
              height: imageHeight,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Animated Content: Heading (Step 3) + Paragraph (Step 4) + Button (Step 5)
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildAnimatedContent({required bool isMobile, required bool isTablet}) {
    final double headingSize = isMobile ? 44 : (isTablet ? 54 : 64);
    final double paragraphSize = isMobile ? 14 : 16;
    final align = isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = isMobile ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ── Typing Heading ──
        _buildTypingHeading(headingSize, textAlign),
        const SizedBox(height: 28),

        // ── Paragraph segments ──
        _FloatingParagraph(
          child: Column(
            crossAxisAlignment: align,
            children: _buildParagraphSegments(paragraphSize, textAlign),
          ),
        ),

        const SizedBox(height: 40),

        // ── Resume Button ──
        ScrollReveal(
          child: const _ResumeButton(),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Typing Heading — splits displayed text at newline into two styled lines
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildTypingHeading(double headingSize, TextAlign textAlign) {
    // Split the currently displayed text at the newline boundary
    const int newlineIndex = 10; // index of '\n' in _fullText ("Creativity\n…")
    final String line1 = _displayedText.length <= newlineIndex
        ? _displayedText
        : _displayedText.substring(0, newlineIndex);
    final String line2 = _displayedText.length > newlineIndex + 1
        ? _displayedText.substring(newlineIndex + 1)
        : '';

    // Determine where the cursor goes
    final bool cursorOnLine1 = _displayedText.length <= newlineIndex;

    final headingStyle = GoogleFonts.spaceGrotesk(
      fontSize: headingSize,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      height: 1.05,
      letterSpacing: -1,
    );

    return Column(
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        // ── Line 1: "Creativity" with gradient ──
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFFA855F7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(Offset.zero & bounds.size),
              child: Text(
                line1,
                style: headingStyle,
              ),
            ),
            if (cursorOnLine1) _AboutBlinkingCursor(fontSize: headingSize),
          ],
        ),

        // ── Line 2: "Is My Passion" in white ──
        if (line2.isNotEmpty || (!cursorOnLine1 && _displayedText.length > newlineIndex))
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                line2,
                style: headingStyle,
              ),
              if (!cursorOnLine1) _AboutBlinkingCursor(fontSize: headingSize),
            ],
          ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Paragraph: 3 semantic segments, each fading up with 80ms stagger
  // ═══════════════════════════════════════════════════════════════════════════

  List<Widget> _buildParagraphSegments(double fontSize, TextAlign textAlign) {
    final baseStyle = GoogleFonts.poppins(
      fontSize: fontSize,
      color: AppColors.textSecondary,
      height: 1.8,
      letterSpacing: 0.2,
    );
    final accentStyle = GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: const Color(0xFFA855F7),
      height: 1.8,
      letterSpacing: 0.2,
    );

    // Three semantic segments with purple highlights preserved
    final segments = <InlineSpan>[
      // Segment 1
      TextSpan(children: [
        TextSpan(text: "I'm a ", style: baseStyle),
        TextSpan(text: "Flutter Developer", style: accentStyle),
        TextSpan(text: " passionate about building beautiful, ", style: baseStyle),
        TextSpan(text: "scalable", style: accentStyle),
        TextSpan(text: ", and ", style: baseStyle),
        TextSpan(text: "high-performance", style: accentStyle),
        TextSpan(text: " mobile and web applications.", style: baseStyle),
      ]),
      // Segment 2
      TextSpan(children: [
        TextSpan(
            text: "I enjoy creating clean architecture, smooth animations, and ",
            style: baseStyle),
        TextSpan(text: "modern UI", style: accentStyle),
        TextSpan(text: " experiences.", style: baseStyle),
      ]),
      // Segment 3
      TextSpan(children: [
        TextSpan(
            text:
                "I'm always learning new technologies and improving my skills to build ",
            style: baseStyle),
        TextSpan(text: "premium digital products", style: accentStyle),
        TextSpan(text: ".", style: baseStyle),
      ]),
    ];

    return List.generate(3, (i) {
      return ScrollReveal(
        child: Text.rich(
          segments[i] as TextSpan,
          textAlign: textAlign,
        ),
      );
    });
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Resume Button — hover scale/glow + continuous pulse animation
// ═══════════════════════════════════════════════════════════════════════════════
class _ResumeButton extends StatefulWidget {
  const _ResumeButton();

  @override
  State<_ResumeButton> createState() => _ResumeButtonState();
}

class _ResumeButtonState extends State<_ResumeButton>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseGlow;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseGlow = Tween<double>(begin: 8.0, end: 18.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => downloadResume(context),
        child: AnimatedBuilder(
          animation: _pulseGlow,
          builder: (context, child) {
            final double glowSpread = _hovered ? 24.0 : _pulseGlow.value;
            final double glowOpacity = _hovered ? 0.65 : 0.35;
            final double scale = _hovered ? 1.05 : 1.0;

            return AnimatedScale(
              scale: scale,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5B21B6), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6)
                          .withValues(alpha: glowOpacity),
                      blurRadius: glowSpread,
                      spreadRadius: _hovered ? 3 : 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.download_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Download Resume',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Blinking Cursor for About Heading — matches heading font size
// ═══════════════════════════════════════════════════════════════════════════════
class _AboutBlinkingCursor extends StatefulWidget {
  final double fontSize;
  const _AboutBlinkingCursor({required this.fontSize});

  @override
  State<_AboutBlinkingCursor> createState() => _AboutBlinkingCursorState();
}

class _AboutBlinkingCursorState extends State<_AboutBlinkingCursor>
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
          fontSize: widget.fontSize,
          color: AppColors.accent,
          fontWeight: FontWeight.w300,
          height: 1.05,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Floating Paragraph — continuous gentle breathing/floating animation
// ═══════════════════════════════════════════════════════════════════════════════
class _FloatingParagraph extends StatefulWidget {
  final Widget child;
  const _FloatingParagraph({required this.child});

  @override
  State<_FloatingParagraph> createState() => _FloatingParagraphState();
}

class _FloatingParagraphState extends State<_FloatingParagraph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _translateAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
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





