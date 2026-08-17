// lib/widgets/skills_section.dart
// Skills section — animated progress-bar layout (no cards / no boxes)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../models/skill_model.dart';
import 'section_header.dart';

class SkillsSection extends StatefulWidget {
  const SkillsSection({super.key});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < kMobileBreakpoint;
    final isTablet = width < kTabletBreakpoint;

    final int columns = isMobile ? 1 : (isTablet ? 2 : 3);

    return VisibilityDetector(
      key: const Key('skills-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1) {
          if (!_visible) setState(() => _visible = true);
        } else if (info.visibleFraction == 0.0) {
          if (_visible) setState(() => _visible = false);
        }
      },
      child: Container(
        key: kSkillsKey,
        width: double.infinity,
        color: AppColors.background,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : (isTablet ? 40 : 100),
          vertical: isMobile ? 60 : 100,
        ),
        child: Column(
          children: [
            const SectionHeader(
              label: 'My Skills',
              title: 'Technologies I Work With',
            ),
            const SizedBox(height: 60),
            _SkillsGrid(
              skills: kSkills,
              columns: columns,
              sectionVisible: _visible,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Grid layout ───────────────────────────────────────────────────────────────
class _SkillsGrid extends StatelessWidget {
  final List<SkillModel> skills;
  final int columns;
  final bool sectionVisible;

  const _SkillsGrid({
    required this.skills,
    required this.columns,
    required this.sectionVisible,
  });

  @override
  Widget build(BuildContext context) {
    // Build rows of [columns] items each
    final List<List<SkillModel>> rows = [];
    for (int i = 0; i < skills.length; i += columns) {
      final end = (i + columns).clamp(0, skills.length);
      rows.add(skills.sublist(i, end));
    }

    return Column(
      children: [
        for (int rowIdx = 0; rowIdx < rows.length; rowIdx++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int colIdx = 0; colIdx < rows[rowIdx].length; colIdx++) ...[
                Expanded(
                  child: _SkillProgressRow(
                    skill: rows[rowIdx][colIdx],
                    delay: Duration(
                        milliseconds: (rowIdx * 50) + (colIdx * 40)),
                    sectionVisible: sectionVisible,
                  ),
                ),
                if (colIdx < rows[rowIdx].length - 1)
                  const SizedBox(width: 40),
              ],
              // Fill remaining columns in last row so spacing stays consistent
              for (int fill = rows[rowIdx].length; fill < columns; fill++) ...[
                const SizedBox(width: 40),
                const Expanded(child: SizedBox()),
              ],
            ],
          ),
          if (rowIdx < rows.length - 1) const SizedBox(height: 20),
        ],
      ],
    );
  }
}

// ── Single skill row with animated progress bar ───────────────────────────────
class _SkillProgressRow extends StatefulWidget {
  final SkillModel skill;
  final Duration delay;
  final bool sectionVisible;

  const _SkillProgressRow({
    required this.skill,
    required this.delay,
    required this.sectionVisible,
  });

  @override
  State<_SkillProgressRow> createState() => _SkillProgressRowState();
}

class _SkillProgressRowState extends State<_SkillProgressRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _barCtrl;
  late Animation<double> _barAnim;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _barCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _barAnim = CurvedAnimation(parent: _barCtrl, curve: Curves.easeInOutCubic);
  }

  @override
  void didUpdateWidget(_SkillProgressRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sectionVisible && !oldWidget.sectionVisible) {
      Future.delayed(widget.delay, () {
        if (mounted) _barCtrl.forward(from: 0);
      });
    } else if (!widget.sectionVisible && oldWidget.sectionVisible) {
      _barCtrl.reset();
    }
  }

  @override
  void dispose() {
    _barCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = AppColors.primary;   // cyan
    final iconColor   = widget.skill.iconColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: _hovered
              ? accentColor.withValues(alpha: 0.06)
              : Colors.transparent,
          border: Border.all(
            color: _hovered
                ? accentColor.withValues(alpha: 0.18)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: icon + name + percentage ──────────────────────
            Row(
              children: [
                // Icon
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withValues(
                        alpha: _hovered ? 0.18 : 0.10),
                    boxShadow: _hovered
                        ? [
                            BoxShadow(
                              color: iconColor.withValues(alpha: 0.35),
                              blurRadius: 12,
                              spreadRadius: 0,
                            )
                          ]
                        : [],
                  ),
                  child: Icon(
                    widget.skill.icon,
                    size: 18,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: 12),
                // Skill name
                Expanded(
                  child: Text(
                    widget.skill.name,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _hovered
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                // Percentage label
                AnimatedBuilder(
                  animation: _barAnim,
                  builder: (context, _) {
                    final displayed =
                        (_barAnim.value * widget.skill.percentage * 100)
                            .round();
                    return Text(
                      '$displayed%',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            // ── Progress bar ────────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Track
                    Container(
                      height: 6,
                      width: constraints.maxWidth,
                      decoration: BoxDecoration(
                        color: AppColors.borderColor.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    // Filled portion
                    AnimatedBuilder(
                      animation: _barAnim,
                      builder: (context, _) {
                        final fillWidth = constraints.maxWidth *
                            _barAnim.value *
                            widget.skill.percentage;
                        return Container(
                          height: 6,
                          width: fillWidth,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            gradient: LinearGradient(
                              colors: [
                                accentColor,
                                AppColors.accent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.45),
                                blurRadius: 8,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}