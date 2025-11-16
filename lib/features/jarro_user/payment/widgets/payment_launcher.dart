import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Works on Android, iOS, Web all
Future<bool> launchUpi(String upiUrl) async {
  if (kIsWeb) {
    // WEB → redirect URL
    try {
      final uri = Uri.parse(upiUrl);
      await launchUrl(uri, webOnlyWindowName: '_self');
      return true;
    } catch (e) {
      return false;
    }
  }

  // MOBILE → Launch external
  return await launchUrl(
    Uri.parse(upiUrl),
    mode: LaunchMode.externalApplication,
  );
}
