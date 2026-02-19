// Mobile/Desktop-specific implementation
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<String> downloadFileImpl({
  required Uint8List bytes,
  required String fileName,
  String mimeType = 'application/octet-stream',
}) async {
  try {
    if (Platform.isAndroid || Platform.isIOS) {
      // Mobile: Save to temp and Share
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      final result = await Share.shareXFiles(
        [XFile(filePath, mimeType: mimeType)],
        text: 'Here is your $fileName',
      );

      if (result.status == ShareResultStatus.success) {
        return "Shared successfully";
      } else {
        return "Share dismissed";
      }
    } else {
      // Desktop: Save to Downloads directory
      Directory? directory;
      try {
        directory = await getDownloadsDirectory();
      } catch (e) {
        // Fallback for systems where downloads directory isn't supported
        directory = await getApplicationDocumentsDirectory();
      }

      // Fallback if directory is null
      directory ??= await getApplicationDocumentsDirectory();

      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return filePath;
    }
  } catch (e) {
    throw Exception('Failed to save/share file: $e');
  }
}
