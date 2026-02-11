import 'dart:typed_data';
import 'file_download_helper_io.dart'
    if (dart.library.html) 'file_download_helper_web.dart';

class FileDownloadHelper {
  /// Downloads a file on web by triggering browser download
  /// Saves to documents directory on mobile/desktop
  static Future<String> downloadFile({
    required Uint8List bytes,
    required String fileName,
    String mimeType = 'application/octet-stream',
  }) async {
    return downloadFileImpl(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
