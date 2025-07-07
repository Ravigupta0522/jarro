import 'package:flutter/foundation.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vfoods/core/common/widgets/loading_dialog.dart';
import 'exports.dart';

class Helpers {
  static bool get isMobile => Get.width < 700;
  static bool get isTablet => Get.width >= 600 && Get.width < 1024;
  static bool get isDesktop => Get.width >= 700;

  static double get height => Get.height;
  static double get width => Get.width;

  static bool get isRequiredPlatformForExcelUpload {
    final context = Get.context;
    if (context == null) return true; // Fallback if context is unavailable

    final isAndroid = GetPlatform.isAndroid;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return !(isAndroid && isLandscape);
  }

  static showSnackBar(String message, {int duration = 3}) {
    Get.rawSnackbar(
      duration: Duration(seconds: duration),
      message: message.isNotEmpty ? message : AppStrings.someThingWentWrong,
      snackPosition: isDesktop ? SnackPosition.TOP : SnackPosition.BOTTOM,
      maxWidth: isDesktop ? width * .5 : width,
      mainButton: InkWell(
        onTap: Get.back,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white)),
          child: const Icon(Icons.close, color: AppColors.white),
        ),
      ),
    );
  }

  static showLoading({final text = ""}) {
    Get.dialog(
      LoadingDialog(text: text),
      barrierDismissible: kDebugMode,
    );
    return;
  }

  static getLoadingWidget() => LoadingAnimationWidget.flickr(
        leftDotColor: AppColors.orange,
        rightDotColor: AppColors.primary,
        size: 100,
      );

  static dismissLoadingWidget() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  static Future<PlatformFile?> pickSingleFile(
      {List<String>? allowedExtensions}) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: allowedExtensions != null ? FileType.custom : FileType.any,
      allowedExtensions: allowedExtensions,
    );

    return result?.files.first;
  }

  static Future<List<PlatformFile>> pickMultipleFiles(
      {List<String>? allowedExtensions}) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: allowedExtensions != null ? FileType.custom : FileType.any,
      allowedExtensions: allowedExtensions,
      allowMultiple: true,
    );

    return result?.files ?? [];
  }

  static hideKeyboard() {
    Get.closeCurrentSnackbar();
    FocusManager.instance.primaryFocus!.unfocus();
  }
}
