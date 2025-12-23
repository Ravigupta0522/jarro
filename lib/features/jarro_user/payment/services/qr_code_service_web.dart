import 'dart:typed_data';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class QrCodeServiceMobile {
  /// Download QR code image on web
  static Future<bool> downloadQrCode(Uint8List imageBytes) async {
    print("QrCodeService: Web Implementation");
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final blob = html.Blob([imageBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', 'qr_code_$timestamp.png')
        ..click();
      html.Url.revokeObjectUrl(url);

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Share QR code image on web
  static Future<bool> shareQrCode(Uint8List imageBytes) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final blob = html.Blob([imageBytes], 'image/png');
      final file =
          html.File([blob], 'qr_code_$timestamp.png', {'type': 'image/png'});

      try {
        await html.window.navigator.share({
          'files': [file],
          'title': 'Payment QR Code',
        });
        return true;
      } catch (e) {
        // Fallback to download
        return downloadQrCode(imageBytes);
      }
    } catch (e) {
      return false;
    }
  }
}
