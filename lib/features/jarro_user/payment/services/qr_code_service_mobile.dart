import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

class QrCodeServiceMobile {
  /// Download QR code image to gallery on mobile
  static Future<bool> downloadQrCode(Uint8List imageBytes) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final result = await ImageGallerySaver.saveImage(
        imageBytes,
        quality: 100,
        name: 'qr_code_$timestamp',
      );

      return result['isSuccess'] ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Share QR code image on mobile
  static Future<bool> shareQrCode(Uint8List imageBytes) async {
    try {
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/qr_code_$timestamp.png';

      final file = File(filePath);
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Payment QR Code',
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
