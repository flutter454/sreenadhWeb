// lib/utils/download_helper_web.dart
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

Future<void> downloadResume(BuildContext context) async {
  try {
    // Load the file from asset bundle
    final bytes = await rootBundle.load('assets/resume/Sreenadh_Resume.pdf');
    final blob = html.Blob([bytes.buffer.asUint8List()], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", "Sreenadh_Resume.pdf")
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  } catch (e) {
    debugPrint('Error downloading resume: $e');
    // Fallback to direct url navigation in case of error
    final anchor = html.AnchorElement(href: 'assets/resume/Sreenadh_Resume.pdf')
      ..setAttribute("download", "Sreenadh_Resume.pdf")
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
  }
}
