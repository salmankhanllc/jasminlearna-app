import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an external link (website, WhatsApp, Instagram, phone dialler).
///
/// Tries the external app first, then the platform default handler. If the
/// link still cannot open, the user is told — with the address shown — so a
/// tap never fails silently.
Future<void> openExternalLink(BuildContext context, String url) async {
  final uri = Uri.parse(url);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {}
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not open the link. Please use: $url')),
    );
  }
}
