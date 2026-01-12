import 'package:flutter/foundation.dart';

// Conditional imports based on platform
import 'web_share_service_io.dart'
    if (dart.library.html) 'web_share_service_web.dart';

/// Service to handle PDF and image sharing on web using the Web Share API
/// On mobile platforms, this service returns false/does nothing as sharing
/// should be handled by platform-specific packages like share_plus
class WebShareService {
  /// Check if Web Share API is available
  static bool get isShareSupported {
    if (!kIsWeb) return false;
    return WebShareServiceImpl.isShareSupported;
  }

  /// Share PDF file using Web Share API
  /// Returns true if sharing was successful or initiated
  /// On mobile, returns false (use platform-specific sharing packages)
  static Future<bool> sharePdf({
    required Uint8List bytes,
    required String filename,
  }) async {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return false;
    }
    return WebShareServiceImpl.sharePdf(bytes: bytes, filename: filename);
  }

  /// Download PDF file directly (for explicit download actions)
  /// Only works on web platform
  static void downloadPdf({
    required Uint8List bytes,
    required String filename,
  }) {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return;
    }
    WebShareServiceImpl.downloadPdf(bytes: bytes, filename: filename);
  }

  /// Share image file using Web Share API (for QR codes, etc.)
  /// Returns true if sharing was successful or initiated
  /// On mobile, returns false (use platform-specific sharing packages)
  static Future<bool> shareImage({
    required Uint8List bytes,
    required String filename,
  }) async {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return false;
    }
    return WebShareServiceImpl.shareImage(bytes: bytes, filename: filename);
  }

  /// Download image file directly (for explicit download actions)
  /// Only works on web platform
  static void downloadImage({
    required Uint8List bytes,
    required String filename,
  }) {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return;
    }
    WebShareServiceImpl.downloadImage(bytes: bytes, filename: filename);
  }
}
