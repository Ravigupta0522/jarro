import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;

// Conditional imports
import 'qr_code_service_mobile.dart' as platform
    if (dart.library.html) 'qr_code_service_web.dart'
    if (dart.library.js) 'qr_code_service_web.dart'
    if (dart.library.js_interop) 'qr_code_service_web.dart';

class QrCodeService {
  /// Capture widget as image
  static Future<Uint8List?> captureWidget(GlobalKey key) async {
    try {
      // Add small delay to ensure widget is fully rendered
      await Future.delayed(const Duration(milliseconds: 100));

      RenderRepaintBoundary? boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) return null;

      // Wait for any pending frames
      await Future.delayed(const Duration(milliseconds: 50));

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  /// Download QR code image (platform-specific)
  static Future<bool> downloadQrCode(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) return false;
    return platform.QrCodeServiceMobile.downloadQrCode(imageBytes);
  }

  /// Share QR code image (platform-specific)
  static Future<bool> shareQrCode(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) return false;
    return platform.QrCodeServiceMobile.shareQrCode(imageBytes);
  }
}
