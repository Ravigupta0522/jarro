// ignore_for_file: avoid_web_libraries_in_flutter
import 'package:flutter/foundation.dart';
import 'dart:js' as js;
import 'dart:html' as html;

/// Service to handle PDF sharing on web using the Web Share API
class WebShareService {
  /// Check if Web Share API is available
  static bool get isShareSupported {
    if (!kIsWeb) return false;

    try {
      return js.context.hasProperty('navigator') &&
          js.context['navigator'].hasProperty('share');
    } catch (e) {
      debugPrint('Error checking share support: $e');
      return false;
    }
  }

  /// Share PDF file using Web Share API
  /// Returns true if sharing was successful or initiated
  static Future<bool> sharePdf({
    required Uint8List bytes,
    required String filename,
  }) async {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return false;
    }

    if (!isShareSupported) {
      debugPrint('WebShareService: Web Share API not supported');
      // Fallback to download
      _downloadPdf(bytes: bytes, filename: filename);
      return true;
    }

    try {
      // Create a Blob from the PDF bytes
      final blob = html.Blob([bytes], 'application/pdf');

      // Create a File object from the Blob
      final file = html.File([blob], filename, {'type': 'application/pdf'});

      // Use the Web Share API
      final shareData = js.JsObject.jsify({
        'files': [file],
        'title': 'Invoice',
        'text': 'Sharing invoice PDF',
      });

      // Call navigator.share()
      await js.context['navigator'].callMethod('share', [shareData]);

      debugPrint('WebShareService: PDF shared successfully');
      return true;
    } catch (e) {
      debugPrint('WebShareService: Error sharing PDF: $e');
      // Fallback to download if share fails
      _downloadPdf(bytes: bytes, filename: filename);
      return true;
    }
  }

  static void _downloadPdf({
    required Uint8List bytes,
    required String filename,
  }) {
    try {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
      debugPrint('WebShareService: PDF downloaded as fallback');
    } catch (e) {
      debugPrint('WebShareService: Error downloading PDF: $e');
    }
  }

  /// Download PDF file directly (for explicit download actions)
  static void downloadPdf({
    required Uint8List bytes,
    required String filename,
  }) {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return;
    }
    _downloadPdf(bytes: bytes, filename: filename);
  }

  /// Share image file using Web Share API (for QR codes, etc.)
  /// Returns true if sharing was successful or initiated
  static Future<bool> shareImage({
    required Uint8List bytes,
    required String filename,
  }) async {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return false;
    }

    if (!isShareSupported) {
      debugPrint('WebShareService: Web Share API not supported');
      // Fallback to download
      _downloadImage(bytes: bytes, filename: filename);
      return true;
    }

    try {
      // Create a Blob from the image bytes
      final blob = html.Blob([bytes], 'image/png');

      // Create a File object from the Blob
      final file = html.File([blob], filename, {'type': 'image/png'});

      // Use the Web Share API
      final shareData = js.JsObject.jsify({
        'files': [file],
        'title': 'QR Code',
        'text': 'Scan this QR to order with JARRO',
      });

      // Call navigator.share()
      await js.context['navigator'].callMethod('share', [shareData]);

      debugPrint('WebShareService: Image shared successfully');
      return true;
    } catch (e) {
      debugPrint('WebShareService: Error sharing image: $e');
      // Fallback to download if share fails
      _downloadImage(bytes: bytes, filename: filename);
      return true;
    }
  }

  /// Download image file directly
  static void _downloadImage({
    required Uint8List bytes,
    required String filename,
  }) {
    try {
      final blob = html.Blob([bytes], 'image/png');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
      debugPrint('WebShareService: Image downloaded');
    } catch (e) {
      debugPrint('WebShareService: Error downloading image: $e');
    }
  }

  /// Download image file directly (for explicit download actions)
  static void downloadImage({
    required Uint8List bytes,
    required String filename,
  }) {
    if (!kIsWeb) {
      debugPrint('WebShareService: Not running on web platform');
      return;
    }
    _downloadImage(bytes: bytes, filename: filename);
  }
}
