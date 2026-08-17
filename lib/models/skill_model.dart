// lib/models/skill_model.dart
// Data model representing a single skill with progress bar support

import 'package:flutter/material.dart';

/// Represents a skill displayed in the Skills section
class SkillModel {
  final String name;
  final IconData icon;
  final Color iconColor;
  final String level; // e.g., "Expert", "Advanced", "Intermediate"
  final double percentage; // 0.0 – 1.0  (e.g. 0.95 for 95%)

  const SkillModel({
    required this.name,
    required this.icon,
    required this.iconColor,
    required this.level,
    this.percentage = 0.75,
  });
}
