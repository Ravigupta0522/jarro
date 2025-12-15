import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vfoods/core/common/widgets/loading_dialog.dart';
import 'exports.dart';

class Helpers {
  /// Common status color helper for invoice/payment/order status as string
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return AppColors.primary;
      case 'delivered':
        return Colors.green;
      case 'preparing':
        return Colors.yellow.shade700;
      case 'ready':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  static Color tableStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return AppColors.green;
      case 'occupied':
        return AppColors.red;
      case 'reserved':
        return AppColors.orange;
      default:
        return AppColors.grey;
    }
  }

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

  static String format(dynamic date, {String pattern = "d MMM yyyy, h:mm a"}) {
    DateTime? dt;

    // Handle null
    if (date == null) return "-";

    // If input is String
    if (date is String) {
      try {
        dt = DateTime.parse(date).toLocal();
      } catch (_) {
        return date; // return original if parsing fails
      }
    }

    // If input is DateTime
    else if (date is DateTime) {
      dt = date.toLocal();
    }

    // If unsupported type
    else {
      return date.toString();
    }

    return DateFormat(pattern).format(dt);
  }

  static String timeAgo(dynamic date) {
    DateTime? dt;

    // null check
    if (date == null) return "-";

    // Parse if string
    if (date is String) {
      try {
        dt = DateTime.parse(date).toLocal();
      } catch (_) {
        return date; // return original if parse fails
      }
    } else if (date is DateTime) {
      dt = date.toLocal();
    } else {
      return date.toString();
    }

    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inSeconds < 60) {
      return "${diff.inSeconds} sec ago";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes} min${diff.inMinutes > 1 ? 's' : ''} ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago";
    } else if (diff.inDays == 0) {
      return "Today";
    } else if (diff.inDays == 1) {
      return "Yesterday";
    } else if (diff.inDays < 7) {
      return "${diff.inDays} days ago";
    } else if (diff.inDays < 14) {
      return "Last week";
    } else if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return "$weeks week${weeks > 1 ? 's' : ''} ago";
    } else if (diff.inDays < 60) {
      return "Last month";
    } else if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return "$months month${months > 1 ? 's' : ''} ago";
    } else if (diff.inDays < 730) {
      return "Last year";
    } else {
      final years = (diff.inDays / 365).floor();
      return "$years year${years > 1 ? 's' : ''} ago";
    }
  }

  static void copyToClipboard(String value) {
    Clipboard.setData(ClipboardData(text: value));
  }
}

extension CustomStringCase on String {
  String capitalizeFirstLetter() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
