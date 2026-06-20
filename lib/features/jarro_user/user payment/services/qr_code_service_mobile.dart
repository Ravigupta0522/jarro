import 'dart:io';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:permission_handler/permission_handler.dart';

class QrCodeServiceMobile {
  /// Download QR code image to gallery on mobile or file system on desktop
  static Future<bool> downloadQrCode(Uint8List imageBytes) async {
    debugPrint("QrCodeService: Mobile Implementation");
    try {
      if (kIsWeb) {
        // --- WEB FALLBACK (If Mobile Service loaded by mistake) ---
        // Try using FilePicker web support if available
        try {
          String? outputFile = await FilePicker.platform.saveFile(
            dialogTitle: 'Save QR Code',
            fileName: 'qr_code_${DateTime.now().millisecondsSinceEpoch}.png',
            type: FileType.image,
            bytes: imageBytes, // Web requires bytes
          );
          if (outputFile != null || kIsWeb) {
            debugPrint("Saved via Web Fallback (FilePicker)");
            return true;
          }
        } catch (e) {
          debugPrint("Web Fallback FilePicker failed: $e");
          // Fallback to ImageGallerySaver will happen below (causing MissingPluginException)
          // So we should return false here or throw specific error
          throw Exception("Web Download Failed: $e");
        }
        return false;
      }

      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // --- DESKTOP STRATEGY ---
        // ... (existing desktop logic)
        try {
          Directory? downloadsDir = await getDownloadsDirectory();
          if (downloadsDir != null) {
            final String fileName =
                'qr_code_${DateTime.now().millisecondsSinceEpoch}.png';
            final String filePath =
                '${downloadsDir.path}${Platform.pathSeparator}$fileName';

            final File file = File(filePath);
            await file.writeAsBytes(imageBytes);
            debugPrint("Saved to Downloads: $filePath");
            return true;
          }
        } catch (e) {
          debugPrint("Downloads directory failed: $e");
        }

        // 2. Fallback: use FilePicker dialog
        try {
          String? outputFile = await FilePicker.platform.saveFile(
            dialogTitle: 'Save QR Code',
            fileName: 'qr_code_${DateTime.now().millisecondsSinceEpoch}.png',
            type: FileType.image,
          );

          if (outputFile != null) {
            await File(outputFile).writeAsBytes(imageBytes);
            debugPrint("Saved via FilePicker: $outputFile");
            return true;
          }
        } catch (e) {
          debugPrint("FilePicker failed: $e");
        }

        return false;
      } else {
        // --- MOBILE STRATEGY ---
        // Request storage permission
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
        }

        // Android 13+ support (Storage permission might be denied, check photos)
        if (status.isDenied || status.isPermanentlyDenied) {
          var photosStatus = await Permission.photos.status;
          if (!photosStatus.isGranted) {
            photosStatus = await Permission.photos.request();
          }
          status = photosStatus;
        }

        if (status.isGranted || status.isLimited) {
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final result = await SaverGallery.saveImage(
            imageBytes,
            quality: 100,
            name: 'qr_code_$timestamp',
            androidRelativePath: "Pictures/QR",
            androidExistNotSave: false,
          );
          return result.isSuccess;
        } else {
          debugPrint("Permission denied");
          // On some devices ImageGallerySaver works without explicit permission (Scoped Storage)
          // So try one last time even if permission "denied" (generic fallback)
          try {
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            final result = await SaverGallery.saveImage(
              imageBytes,
              quality: 100,
              name: 'qr_code_$timestamp',
              androidRelativePath: "Pictures/QR",
              androidExistNotSave: false,
            );
            return result.isSuccess;
          } catch (e) {
            return false;
          }
        }
      }
    } catch (e) {
      debugPrint("General Download Error: $e");
      // Rethrow to let controller handle/show message
      throw Exception("Save failed: $e");
    }
  }

  /// Share QR code image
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
      debugPrint("Share Error: $e");
      return false;
    }
  }
}
