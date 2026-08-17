// lib/widgets/footer.dart
// Footer — copyright, social links, back-to-top button

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/url_launcher_service.dart';
import 'scroll_reveal.dart';

class FooterWidget extends StatelessWidget {
  final ScrollController scrollController;
  const FooterWidget({super.key, required this.scrollController});

  void _backToTop() {
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < kMobileBreakpoint;

    return Container(
      width: double.infinity,
      color: AppColors.cardBg,
      child: Column(
        children: [
          // Top divider gradient
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 24 : 100,
              vertical: 40,
            ),
            child: isMobile
                ? _buildMobileFooter(context)
                : _buildDesktopFooter(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopFooter(BuildContext context) {
    return Row(
      children: [
        // Logo + copyright
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScrollReveal(child: _buildLogo()),
            const SizedBox(height: 8),
            ScrollReveal(
              child: Text(
                '© ${DateTime.now().year} $kName. All rights reserved.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 4),
            ScrollReveal(
              child: Text(
                'Built with Flutter ❤️',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        // Social icons
        _buildSocialRow(context),
        const SizedBox(width: 32),
        // Back to top
        ScrollReveal(child: _BackToTopButton(onTap: _backToTop)),
      ],
    );
  }

  Widget _buildMobileFooter(BuildContext context) {
    return Column(
      children: [
        ScrollReveal(child: _buildLogo()),
        const SizedBox(height: 16),
        _buildSocialRow(context),
        const SizedBox(height: 20),
        ScrollReveal(child: _BackToTopButton(onTap: _backToTop)),
        const SizedBox(height: 20),
        ScrollReveal(
          child: Text(
            '© ${DateTime.now().year} $kName. All rights reserved.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 4),
        ScrollReveal(
          child: Text(
            'Built with Flutter ❤️',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return ShaderMask(
      shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
      child: Text(
        kName,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSocialRow(BuildContext context) {
    final socials = [
      {'icon': Icons.code_rounded,       'url': kGithubUrl,   'color': AppColors.githubColor},
      {'icon': Icons.work_rounded,        'url': kLinkedInUrl, 'color': AppColors.linkedinColor},
      {'icon': Icons.chat_bubble_rounded, 'url': kWhatsappUrl, 'color': AppColors.whatsappColor},
      {'icon': Icons.mail_rounded,        'url': 'mailto:$kEmail', 'color': AppColors.emailColor},
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: socials.map((s) {
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ScrollReveal(
            child: _FooterIcon(
              icon: s['icon'] as IconData,
              color: s['color'] as Color,
              url: s['url'] as String,
              context: context,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Footer Icon ───────────────────────────────────────────────────────────────
class _FooterIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String url;
  final BuildContext context;
  const _FooterIcon(
      {required this.icon,
      required this.color,
      required this.url,
      required this.context});

  @override
  State<_FooterIcon> createState() => _FooterIconState();
}

class _FooterIconState extends State<_FooterIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => UrlLauncherService.openUrl(widget.context, widget.url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _hovered
                ? widget.color.withValues(alpha: 0.15)
                : Colors.transparent,
            border: Border.all(
              color: _hovered ? widget.color : AppColors.borderColor,
            ),
          ),
          child: Icon(widget.icon,
              size: 18,
              color: _hovered ? widget.color : AppColors.textMuted),
        ),
      ),
    );
  }
}

// ── Back to Top Button ────────────────────────────────────────────────────────
class _BackToTopButton extends StatefulWidget {
  final VoidCallback onTap;
  const _BackToTopButton({required this.onTap});

  @override
  State<_BackToTopButton> createState() => _BackToTopButtonState();
}

class _BackToTopButtonState extends State<_BackToTopButton> {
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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: _hovered ? AppColors.primaryGradient : null,
            color: _hovered ? null : Colors.transparent,
            border: Border.all(
              color: _hovered ? Colors.transparent : AppColors.borderColor,
            ),
            boxShadow: _hovered
                ? [BoxShadow(color: AppColors.glowColor, blurRadius: 16)]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_upward_rounded,
                size: 16,
                color: _hovered ? AppColors.background : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Back to Top',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _hovered ? AppColors.background : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
