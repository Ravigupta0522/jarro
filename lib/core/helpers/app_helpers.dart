import 'exports.dart';

class Helpers {
  static bool get isMobile => Get.width < 600;

  static bool get isTablet => Get.width >= 600 && Get.width < 1024;

  static bool get isDesktop => Get.width >= 700;
}
