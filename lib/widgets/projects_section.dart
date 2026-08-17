// lib/widgets/projects_section.dart
// Projects section — hover-animated cards with screenshots, features, and links

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../models/project_model.dart';
import '../services/url_launcher_service.dart';
import 'section_header.dart';
import 'scroll_reveal.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < kMobileBreakpoint;
    final isTablet = width < kTabletBreakpoint;

    return VisibilityDetector(
      key: const Key('projects-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1) {
          if (!_visible) {
            setState(() => _visible = true);
          }
        } else if (info.visibleFraction == 0.0) {
          if (_visible) {
            setState(() => _visible = false);
          }
        }
      },
      child: Container(
        key: kProjectsKey,
        width: double.infinity,
        color: AppColors.sectionBg,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : (isTablet ? 40 : 100),
          vertical: isMobile ? 60 : 100,
        ),
        child: Column(
          children: [
            const SectionHeader(
              label: 'My Work',
              title: 'Featured Projects',
            ),
            const SizedBox(height: 60),
            // Project cards grid
            isMobile
                ? _buildSingleColumn()
                : _buildDoubleColumn(isTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleColumn() {
    return Column(
      children: kProjects.map((project) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: ScrollReveal(
            child: _ProjectCard(project: project),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDoubleColumn(bool isTablet) {
    // Build 2-column grid manually for flexibility
    final rows = <Widget>[];
    for (int i = 0; i < kProjects.length; i += 2) {
      final hasSecond = i + 1 < kProjects.length;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ScrollReveal(
                  child: _ProjectCard(project: kProjects[i]),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: hasSecond
                    ? ScrollReveal(
                        child: _ProjectCard(project: kProjects[i + 1]),
                      )
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

// ── Project Card ──────────────────────────────────────────────────────────────
class _ProjectCard extends StatefulWidget {
  final ProjectModel project;
  const _ProjectCard({required this.project});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -8 : 0, 0),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered ? AppColors.primary : AppColors.borderColor,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.3),
              blurRadius: _hovered ? 30 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screenshot image
              _buildScreenshot(),
              // Content
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      widget.project.title,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Description
                    Text(
                      widget.project.description,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    // Technology chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.project.technologies
                          .map((t) => _TechChip(label: t))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    // Features list (first 3)
                    ...widget.project.features.take(3).map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded,
                                    size: 12, color: AppColors.accent),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    f,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    const SizedBox(height: 14),
                    // Action buttons
                    Row(
                      children: [
                        if (widget.project.githubUrl != null)
                          Expanded(
                            child: _ProjectButton(
                              label: 'GitHub',
                              icon: Icons.code_rounded,
                              isPrimary: false,
                              onTap: () => UrlLauncherService.openUrl(
                                  context, widget.project.githubUrl!),
                            ),
                          ),
                        if (widget.project.githubUrl != null &&
                            widget.project.liveDemoUrl != null)
                          const SizedBox(width: 9),
                        if (widget.project.liveDemoUrl != null)
                          Expanded(
                            child: _ProjectButton(
                              label: 'Live Demo',
                              icon: Icons.open_in_new_rounded,
                              isPrimary: true,
                              onTap: () => UrlLauncherService.openUrl(
                                  context, widget.project.liveDemoUrl!),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreenshot() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          child: SizedBox(
            height: 150,
            width: double.infinity,
            child: Image.asset(
              widget.project.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) => Container(
                height: 150,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      AppColors.accent.withValues(alpha: 0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.phone_android_rounded,
                    size: 45, color: AppColors.primary),
              ),
            ),
          ),
        ),
        // Gradient overlay at bottom of image
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.cardBg.withValues(alpha: 0.9),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Tech Chip ──────────────────────────────────────────────────────────────────
class _TechChip extends StatelessWidget {
  final String label;
  const _TechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ── Project Button ─────────────────────────────────────────────────────────────
class _ProjectButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;
  const _ProjectButton(
      {required this.label,
      required this.icon,
      required this.isPrimary,
      required this.onTap});

  @override
  State<_ProjectButton> createState() => _ProjectButtonState();
}

class _ProjectButtonState extends State<_ProjectButton> {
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
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: widget.isPrimary
                ? (_hovered ? AppColors.primaryGradient : null)
                : null,
            color: widget.isPrimary
                ? (_hovered ? null : AppColors.primary.withValues(alpha: 0.1))
                : (_hovered
                    ? AppColors.borderColor
                    : AppColors.background.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.isPrimary ? AppColors.primary : AppColors.borderColor,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon,
                  size: 14,
                  color: widget.isPrimary
                      ? (_hovered ? AppColors.background : AppColors.primary)
                      : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: widget.isPrimary
                      ? (_hovered ? AppColors.background : AppColors.primary)
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
