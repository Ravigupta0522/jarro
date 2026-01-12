import 'package:flutter/foundation.dart';

/// Mobile/IO stub implementation of WebShareService
/// This is used when running on mobile platforms where web APIs are not available
class WebShareServiceImpl {
  /// Check if Web Share API is available (always false on mobile)
  static bool get isShareSupported => false;

  /// Share PDF file - not supported on mobile through this service
  static Future<bool> sharePdf({
    required Uint8List bytes,
    required String filename,
  }) async {
    debugPrint('WebShareService: Not available on mobile platform');
    return false;
  }

  /// Download PDF file - not supported on mobile through this service
  static void downloadPdf({
    required Uint8List bytes,
    required String filename,
  }) {
    debugPrint('WebShareService: Not available on mobile platform');
  }

  /// Share image file - not supported on mobile through this service
  static Future<bool> shareImage({
    required Uint8List bytes,
    required String filename,
  }) async {
    debugPrint('WebShareService: Not available on mobile platform');
    return false;
  }

  /// Download image file - not supported on mobile through this service
  static void downloadImage({
    required Uint8List bytes,
    required String filename,
  }) {
    debugPrint('WebShareService: Not available on mobile platform');
  }
}
