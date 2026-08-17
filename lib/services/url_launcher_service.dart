// lib/services/url_launcher_service.dart
// Centralized service for opening external URLs

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherService {
  UrlLauncherService._();

  /// Opens any URL; shows a SnackBar on failure.
  static Future<void> openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showError(messenger, 'Could not open: $url');
      }
    } catch (_) {
      _showError(messenger, 'Failed to open link.');
    }
  }

  /// Opens an email compose intent.
  static Future<void> openEmail(BuildContext context, String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showError(messenger, 'No email app found.');
      }
    } catch (_) {
      _showError(messenger, 'Failed to open email.');
    }
  }

  static void _showError(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1E1E2E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
