// lib/widgets/experience_section.dart
// Experience section — modern center-line vertical timeline (no cards/boxes)

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import 'section_header.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Section root
// ─────────────────────────────────────────────────────────────────────────────
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < kMobileBreakpoint;
    final isTablet = width < kTabletBreakpoint;

    return Container(
      key: kExperienceKey,
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : (isTablet ? 48 : 120),
        vertical: isMobile ? 64 : 100,
      ),
      child: Column(
        children: [
          // Unchanged section header widget
          const SectionHeader(label: 'Experience', title: 'My Journey'),
          const SizedBox(height: 72),

          // Timeline — constrained to a comfortable max width
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                for (int i = 0; i < kExperience.length; i++)
                  _TimelineRow(
                    data: kExperience[i],
                    index: i,
                    isLast: i == kExperience.length - 1,
                    isMobile: isMobile,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// One full timeline row  (left | center | right)
// ─────────────────────────────────────────────────────────────────────────────
class _TimelineRow extends StatefulWidget {
  final Map<String, dynamic> data;
  final int index;
  final bool isLast;
  final bool isMobile;

  const _TimelineRow({
    required this.data,
    required this.index,
    required this.isLast,
    required this.isMobile,
  });

  @override
  State<_TimelineRow> createState() => _TimelineRowState();
}

class _TimelineRowState extends State<_TimelineRow>
    with TickerProviderStateMixin {
  // ── Scroll-reveal state ───────────────────────────────────────────────────
  bool _visible = false;
  Timer? _delayTimer;
  final Key _visKey = UniqueKey();

  // ── Dot pulse (current role) ──────────────────────────────────────────────
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  // ── Slide-in animations ───────────────────────────────────────────────────
  late final AnimationController _revealCtrl;
  late final Animation<double> _fadeLeft;   // left column fades in from left
  late final Animation<double> _fadeRight;  // right column fades in from right
  late final Animation<double> _slideLeft;
  late final Animation<double> _slideRight;
  late final Animation<double> _dotScale;   // dot scales in

  @override
  void initState() {
    super.initState();

    // Dot pulse — only for the "current" entry
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    if (widget.data['isCurrent'] == true) {
      _pulseCtrl.repeat(reverse: true);
    }

    // Reveal animations
    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    _fadeLeft = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _revealCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );
    _slideLeft = Tween<double>(begin: -30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _revealCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );

    _dotScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _revealCtrl,
        curve: const Interval(0.2, 0.6, curve: Curves.elasticOut),
      ),
    );

    _fadeRight = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _revealCtrl,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
    _slideRight = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _revealCtrl,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _pulseCtrl.dispose();
    _revealCtrl.dispose();
    super.dispose();
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (info.visibleFraction > 0.12) {
      if (!_visible) {
        final delay = Duration(milliseconds: 50 * widget.index);
        if (delay == Duration.zero) {
          if (mounted) {
            setState(() => _visible = true);
            _revealCtrl.forward(from: 0);
          }
        } else {
          _delayTimer = Timer(delay, () {
            if (mounted) {
              setState(() => _visible = true);
              _revealCtrl.forward(from: 0);
            }
          });
        }
      }
    } else if (info.visibleFraction == 0.0) {
      _delayTimer?.cancel();
      _delayTimer = null;
      if (_visible) {
        if (mounted) {
          setState(() => _visible = false);
          _revealCtrl.reverse();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCurrent = widget.data['isCurrent'] == true;
    final List<String> bullets =
        List<String>.from(widget.data['description'] as List);
    final String duration = widget.data['duration'] as String;

    // On mobile, switch to single-column stacked layout
    if (widget.isMobile) {
      return _buildMobileLayout(isCurrent, bullets, duration);
    }
    return _buildDesktopLayout(isCurrent, bullets, duration);
  }

  // ── Desktop: three-column layout ──────────────────────────────────────────
  //
  // FIX: Replaced IntrinsicHeight + Row(CrossAxisAlignment.stretch) with Stack.
  //
  // ROOT CAUSE OF OVERFLOW:
  //   IntrinsicHeight calls getMaxIntrinsicHeight(allocatedWidth) on each child.
  //   _RightColumn gets allocatedWidth = (960 - 150) / 2 = 405 px → text measured
  //   at 362 px after padding/dot/gap. At fontSize 16 Poppins, "Fixed bugs and
  //   improved app performance." is borderline: intrinsic measurement says "1 line"
  //   but floating-point font metrics make it wrap at render time → actual height
  //   exceeds the tight height IntrinsicHeight set → BOTTOM OVERFLOWED BY 26 PX.
  //   (26 px = 1 wrapped line × 16 × 1.6 line-height = 25.6 ≈ 26 px ✓)
  //
  // HOW THE FIX WORKS:
  //   • Main Row (CrossAxisAlignment.start): left | SizedBox(150) placeholder | right.
  //     Left/right columns receive LOOSE height → size to natural content → no overflow.
  //   • Positioned.fill overlay Row (CrossAxisAlignment.stretch): gives _CenterColumn
  //     a TIGHT height = Stack height (= tallest side column). _CenterColumn's inner
  //     Column is bounded → Expanded connector line fills the gap correctly. ✓
  Widget _buildDesktopLayout(
    bool isCurrent,
    List<String> bullets,
    String duration,
  ) {
    return VisibilityDetector(
      key: _visKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: Stack(
        children: [
          // ── Main row: left | 150 px gap | right ─────────────────────────
          // CrossAxisAlignment.start → left/right columns size to natural height.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LEFT column
              Expanded(
                child: AnimatedBuilder(
                  animation: _revealCtrl,
                  builder: (_, child) => Opacity(
                    opacity: _fadeLeft.value,
                    child: Transform.translate(
                      offset: Offset(_slideLeft.value, 0),
                      child: child,
                    ),
                  ),
                  child: _LeftColumn(
                    role: widget.data['role'] as String,
                    company: widget.data['company'] as String,
                    isCurrent: isCurrent,
                  ),
                ),
              ),
              // Reserve horizontal space — no content here; center is in overlay
              const SizedBox(width: 150),
              // RIGHT column
              Expanded(
                child: AnimatedBuilder(
                  animation: _revealCtrl,
                  builder: (_, child) => Opacity(
                    opacity: _fadeRight.value,
                    child: Transform.translate(
                      offset: Offset(_slideRight.value, 0),
                      child: child,
                    ),
                  ),
                  child: _RightColumn(bullets: bullets),
                ),
              ),
            ],
          ),

          // ── Center overlay: Positioned.fill → bounded height for Column ─
          // Positioned.fill gives this child tight height = Stack height.
          // Row(CrossAxisAlignment.stretch) passes that tight height to _CenterColumn.
          // _CenterColumn's Column is bounded → Expanded connector line works. ✓
          Positioned.fill(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(), // mirrors the left Expanded column's width
                _CenterColumn(
                  duration: duration,
                  isLast: widget.isLast,
                  isCurrent: isCurrent,
                  dotScale: _dotScale,
                  pulseAnim: _pulseAnim,
                  pulseCtrl: _pulseCtrl,
                ),
                const Spacer(), // mirrors the right Expanded column's width
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Mobile: stacked layout ─────────────────────────────────────────────────
  Widget _buildMobileLayout(
    bool isCurrent,
    List<String> bullets,
    String duration,
  ) {
    return VisibilityDetector(
      key: _visKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thin left line + dot
          _MobileLine(
            isLast: widget.isLast,
            isCurrent: isCurrent,
            dotScale: _dotScale,
            pulseAnim: _pulseAnim,
            pulseCtrl: _pulseCtrl,
          ),

          const SizedBox(width: 16),

          // Content stacked vertically
          Expanded(
            child: AnimatedBuilder(
              animation: _revealCtrl,
              builder: (_, child) => Opacity(
                opacity: _fadeRight.value,
                child: Transform.translate(
                  offset: Offset(0, _slideRight.value * 0.5),
                  child: child,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Duration label
                    Text(
                      duration,
                      style: GoogleFonts.poppins(
                        fontSize: 14, // ↑ 11 → 14
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Role
                    Text(
                      widget.data['role'] as String,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 22, // ↑ 18 → 22
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Company
                    _CompanyLabel(
                      company: widget.data['company'] as String,
                      isCurrent: isCurrent,
                    ),

                    const SizedBox(height: 14),

                    // Bullet points
                    ..._buildBullets(bullets, 15), // ↑ 13 → 15
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LEFT column widget  (role + company)
// ─────────────────────────────────────────────────────────────────────────────
class _LeftColumn extends StatelessWidget {
  final String role;
  final String company;
  final bool isCurrent;

  const _LeftColumn({
    required this.role,
    required this.company,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Align text to the right so it flows toward the center line
      padding: const EdgeInsets.only(right: 28, bottom: 56),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // "Now" indicator for current role
          if (isCurrent) ...[
            const _NowBadge(),
            const SizedBox(height: 8),
          ],

          // Role title
          Text(
            role,
            textAlign: TextAlign.right,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 26, // ↑ 20 → 26
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
          ),

          const SizedBox(height: 6),

          // Company
          _CompanyLabel(company: company, isCurrent: isCurrent),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CENTER column widget  (duration text + glowing dot + connector line)
// ─────────────────────────────────────────────────────────────────────────────
class _CenterColumn extends StatelessWidget {
  final String duration;
  final bool isLast;
  final bool isCurrent;
  final Animation<double> dotScale;
  final Animation<double> pulseAnim;
  final AnimationController pulseCtrl;

  const _CenterColumn({
    required this.duration,
    required this.isLast,
    required this.isCurrent,
    required this.dotScale,
    required this.pulseAnim,
    required this.pulseCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150, // ↑ 130 → 150 (room for larger duration text)
      child: Column(
        children: [
          // Duration label above the dot
          Text(
            duration,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14, // ↑ 11 → 14
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 10),

          // Glowing dot — scales in + pulses for current role
          AnimatedBuilder(
            animation: Listenable.merge([dotScale, pulseAnim]),
            builder: (_, _) {
              final glowAlpha =
                  isCurrent ? pulseAnim.value * 0.7 : 0.4;
              final glowBlur =
                  isCurrent ? pulseAnim.value * 20.0 : 10.0;
              final glowSpread =
                  isCurrent ? pulseAnim.value * 3.0 : 0.0;

              return Transform.scale(
                scale: dotScale.value,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: glowAlpha),
                        blurRadius: glowBlur,
                        spreadRadius: glowSpread,
                      ),
                    ],
                  ),
                  // Inner dark circle for a ring effect
                  child: Center(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Glowing connector line to the next entry
          if (!isLast)
            Expanded(
              child: Container(
                width: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.6),
                      AppColors.primary.withValues(alpha: 0.06),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            )
          else
            // Bottom spacing so the last row isn't cramped
            const SizedBox(height: 48),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RIGHT column widget  (bullet points)
// ─────────────────────────────────────────────────────────────────────────────
class _RightColumn extends StatelessWidget {
  final List<String> bullets;
  const _RightColumn({required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Mirror of left column — align text away from the center line
      padding: const EdgeInsets.only(left: 28, bottom: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _buildBullets(bullets, 16), // ↑ 14 → 16
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mobile-only left line + dot widget
// ─────────────────────────────────────────────────────────────────────────────
class _MobileLine extends StatelessWidget {
  final bool isLast;
  final bool isCurrent;
  final Animation<double> dotScale;
  final Animation<double> pulseAnim;
  final AnimationController pulseCtrl;

  const _MobileLine({
    required this.isLast,
    required this.isCurrent,
    required this.dotScale,
    required this.pulseAnim,
    required this.pulseCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      child: Column(
        children: [
          // Dot
          AnimatedBuilder(
            animation: Listenable.merge([dotScale, pulseAnim]),
            builder: (_, _) {
              return Transform.scale(
                scale: dotScale.value,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(
                          alpha: isCurrent ? pulseAnim.value * 0.65 : 0.35,
                        ),
                        blurRadius: isCurrent ? pulseAnim.value * 16 : 8,
                        spreadRadius: isCurrent ? pulseAnim.value * 2 : 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Connector line
          if (!isLast)
            Expanded(
              child: Container(
                width: 2,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.55),
                      AppColors.primary.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            )
          else
            const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────────

/// Gradient bullet dot + text — shared between desktop right column and mobile
List<Widget> _buildBullets(List<String> bullets, double fontSize) {
  return bullets
      .map(
        (b) => Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  b,
                  style: GoogleFonts.poppins(
                    fontSize: fontSize,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      )
      .toList();
}

/// Company name with building icon
class _CompanyLabel extends StatelessWidget {
  final String company;
  final bool isCurrent;
  const _CompanyLabel({required this.company, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.business_rounded,
          size: 15, // ↑ 13 → 15
          color: isCurrent ? AppColors.accent : AppColors.textMuted,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            company,
            style: GoogleFonts.poppins(
              fontSize: 15, // ↑ 13 → 15
              color: isCurrent ? AppColors.accent : AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Animated "● Now" badge for the current role (no box — just text + dot)
class _NowBadge extends StatefulWidget {
  const _NowBadge();

  @override
  State<_NowBadge> createState() => _NowBadgeState();
}

class _NowBadgeState extends State<_NowBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _blink;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    _blink = Tween<double>(begin: 0.25, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blink,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: _blink.value,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: _blink.value * 0.7),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Currently Here',
            style: GoogleFonts.poppins(
              fontSize: 13, // ↑ 11 → 13
              color: AppColors.primary.withValues(alpha: 0.85),
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
