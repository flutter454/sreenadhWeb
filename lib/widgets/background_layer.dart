// lib/widgets/background_layer.dart
// Premium luxury dark background with radial glows — covers entire portfolio.

import 'package:flutter/material.dart';
import '../utils/colors.dart';

/// A full-screen background layer that renders the premium gradient
/// and decorative radial glows. Drop this into a [Stack] behind
/// all other content so the effect covers every section seamlessly.
class BackgroundLayer extends StatelessWidget {
  const BackgroundLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          // ── Base linear gradient (moved to HTML body) ──────────────
          const SizedBox.shrink(),

          // ── Centre radial purple glow ──────────────────────────────
          Center(
            child: Container(
              width: 1000,
              height: 1000,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.centralGlow.withValues(alpha: 0.30),
                    blurRadius: 450,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
          ),

          // ── Top-left corner glow (8 %) ─────────────────────────────
          Positioned(
            top: -400,
            left: -400,
            child: _glowCircle(0.08),
          ),

          // ── Top-right corner glow (6 %) ────────────────────────────
          Positioned(
            top: -400,
            right: -400,
            child: _glowCircle(0.06),
          ),

          // ── Bottom-left corner glow (8 %) ──────────────────────────
          Positioned(
            bottom: -400,
            left: -400,
            child: _glowCircle(0.08),
          ),

          // ── Bottom-right corner glow (10 %) ────────────────────────
          Positioned(
            bottom: -400,
            right: -400,
            child: _glowCircle(0.10),
          ),
        ],
      ),
    );
  }

  /// Reusable corner glow — a large, heavily blurred purple circle.
  static Widget _glowCircle(double opacity) {
    return Container(
      width: 800,
      height: 800,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.cornerGlow.withValues(alpha: opacity),
            blurRadius: 450,
            spreadRadius: 0,
          ),
        ],
      ),
    );
  }
}
