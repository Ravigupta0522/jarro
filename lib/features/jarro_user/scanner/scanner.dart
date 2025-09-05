import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/core/common/widgets/scaffold.dart';
import 'package:vfoods/features/jarro_user/scanner/controller/scanner_controller.dart';

class QrScannerScreen extends GetView<ScannerController> {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const double scanBoxSize = 260;

    return AppScaffold(
      isShowAppBar: false,
      backgroundColor: AppColors.primaryAmazon,
      body: Stack(
        children: [
          Container(color: AppColors.primaryAmazon),

          Align(
            alignment: Alignment.center,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: scanBoxSize,
                height: scanBoxSize,
                child: MobileScanner(
                  controller: controller.cameraController,
                  onDetect: controller.onDetect,
                ),
              ),
            ),
          ),

          // Border highlight
          Align(
            alignment: Alignment.center,
            child: Container(
              width: scanBoxSize,
              height: scanBoxSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),

          // Top message
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Text(
              "Place the QR code inside the box to scan",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Bottom controls (torch + camera flip)
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      controller.torchOn.value
                          ? Icons.flash_on
                          : Icons.flash_off,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: controller.toggleTorch,
                  ),
                  const SizedBox(width: 32),
                  IconButton(
                    icon: const Icon(Icons.cameraswitch,
                        color: Colors.white, size: 32),
                    onPressed: controller.switchCamera,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
