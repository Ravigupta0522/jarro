import 'package:intl/intl.dart';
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
      message: message.isNotEmpty ? message : AppStrings.someThingWentWrong.tr,
      snackPosition: isDesktop ? SnackPosition.TOP : SnackPosition.BOTTOM,
      maxWidth: isDesktop ? width * .5 : width,
      mainButton: InkWell(
        onTap: () => Get.closeCurrentSnackbar(),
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
      barrierColor: Colors.black.withOpacity(0.5),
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
    FocusManager.instance.primaryFocus?.unfocus();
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

  /// Parse a time string (HH:mm) to TimeOfDay
  /// Example: "09:30" -> TimeOfDay(hour: 9, minute: 30)
  static TimeOfDay parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  /// Format TimeOfDay to string (HH:mm)
  /// Example: TimeOfDay(hour: 9, minute: 30) -> "09:30"
  static String formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  /// Format time string to 12-hour format
  /// Example: "09:30" -> "9:30 AM"
  static String formatTime12Hour(String time) {
    final timeOfDay = parseTime(time);
    final hour = timeOfDay.hour;
    final minute = timeOfDay.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  /// Get current time as TimeOfDay
  static TimeOfDay getCurrentTime() {
    final now = DateTime.now();
    return TimeOfDay(hour: now.hour, minute: now.minute);
  }

  /// Compare two time strings (HH:mm format)
  /// Returns: -1 if time1 < time2, 0 if equal, 1 if time1 > time2
  static int compareTime(String time1, String time2) {
    final t1 = parseTime(time1);
    final t2 = parseTime(time2);

    if (t1.hour != t2.hour) {
      return t1.hour.compareTo(t2.hour);
    }
    return t1.minute.compareTo(t2.minute);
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
