// lib/main.dart
// Entry point — sets up Material 3 dark theme with custom colors and fonts

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'utils/colors.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sreenadh | Flutter Developer',

      // ── Theme ─────────────────────────────────────────────────────────────
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.cardBg,
        ),
        scaffoldBackgroundColor: Colors.transparent,

        // Typography — Poppins for body, Space Grotesk for headings
        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData.dark().textTheme,
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),

        // Scrollbar style
        scrollbarTheme: ScrollbarThemeData(
          thumbColor: WidgetStateProperty.all(
            AppColors.primary.withValues(alpha: 0.4),
          ),
          trackColor: WidgetStateProperty.all(
            AppColors.borderColor.withValues(alpha: 0.2),
          ),
        ),
      ),

      home: const HomeScreen(),
    );
  }
}
