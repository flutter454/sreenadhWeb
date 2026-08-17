// lib/widgets/contact_section.dart
// Contact section — animated cards for Email, LinkedIn, GitHub, WhatsApp

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/url_launcher_service.dart';
import 'section_header.dart';
import 'scroll_reveal.dart';

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  bool _visible = false;

  static const List<Map<String, dynamic>> _contacts = [
    {
      'label': 'Email',
      'value': kEmail,
      'icon': Icons.mail_rounded,
      'color': AppColors.emailColor,
      'actionUrl': 'mailto:$kEmail',
      'isEmail': true,
    },
    {
      'label': 'LinkedIn',
      'value': 'Connect with me',
      'icon': Icons.work_rounded,
      'color': AppColors.linkedinColor,
      'actionUrl': kLinkedInUrl,
      'isEmail': false,
    },
    {
      'label': 'GitHub',
      'value': 'View my code',
      'icon': Icons.code_rounded,
      'color': AppColors.githubColor,
      'actionUrl': kGithubUrl,
      'isEmail': false,
    },
    {
      'label': 'WhatsApp',
      'value': 'Chat with me',
      'icon': Icons.chat_rounded,
      'color': AppColors.whatsappColor,
      'actionUrl': kWhatsappUrl,
      'isEmail': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < kMobileBreakpoint;
    final isTablet = width < kTabletBreakpoint;

    int crossAxisCount;
    if (isMobile) {
      crossAxisCount = 1;
    } else if (isTablet) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 4;
    }

    return VisibilityDetector(
      key: const Key('contact-section'),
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
        key: kContactKey,
        width: double.infinity,
        color: AppColors.sectionBg,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : (isTablet ? 40 : 100),
          vertical: isMobile ? 60 : 100,
        ),
        child: Column(
          children: [
            const SectionHeader(
              label: "Let's Talk",
              title: 'Get In Touch',
            ),
            const SizedBox(height: 20),
            ScrollReveal(
              child: Text(
                "I'm currently open to new opportunities. Whether you have a question,\na project idea, or just want to say hi — my inbox is always open!",
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  height: 1.8,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 60),
            // Contact cards
            crossAxisCount == 1
                ? Column(
                    children: _contacts.map((contact) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ScrollReveal(
                          child: _ContactCard(data: contact),
                        ),
                      );
                    }).toList(),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final double cardWidth = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;
                      // Ensure card height is at least 260px to fit all elements
                      final double dynamicAspectRatio = (cardWidth / 265).clamp(0.7, 1.5);
                      
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: dynamicAspectRatio,
                        ),
                        itemCount: _contacts.length,
                        itemBuilder: (context, index) {
                          return ScrollReveal(
                            child: _ContactCard(data: _contacts[index]),
                          );
                        },
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

// ── Contact Card ──────────────────────────────────────────────────────────────
class _ContactCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const _ContactCard({required this.data});

  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.data['color'] as Color;
    final isEmail = widget.data['isEmail'] as bool;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (isEmail) {
            UrlLauncherService.openEmail(
                context, widget.data['actionUrl'] as String);
          } else {
            UrlLauncherService.openUrl(
                context, widget.data['actionUrl'] as String);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: _hovered
                ? color.withValues(alpha: 0.08)
                : AppColors.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered ? color : AppColors.borderColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? color.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.2),
                blurRadius: _hovered ? 24 : 8,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsing icon circle
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (context, _) {
                  return Transform.scale(
                    scale: _hovered ? 1.1 : _pulseAnim.value,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withValues(alpha: _hovered ? 0.2 : 0.12),
                        boxShadow: _hovered
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.4),
                                  blurRadius: 20,
                                )
                              ]
                            : [],
                      ),
                      child: Icon(widget.data['icon'] as IconData,
                          size: 30, color: color),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              // Label
              Text(
                widget.data['label'] as String,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _hovered ? color : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              // Value
              Text(
                widget.data['value'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              // Arrow indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _hovered
                      ? color.withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: _hovered
                          ? color.withValues(alpha: 0.6)
                          : AppColors.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Connect',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _hovered ? color : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded,
                        size: 14,
                        color: _hovered ? color : AppColors.textSecondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
