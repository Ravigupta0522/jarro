import 'package:flutter/foundation.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
  final AuthController authController = Get.find<AuthController>();
  String? prmData = '322023439939408761575399';
  // String? prmData = '322023439939408761575399';

  @override
  void onInit() {
    if (!kDebugMode) {
      prmData = Uri.base.queryParameters['data'];
    }
    initializeController();

    super.onInit();
  }

  initializeController() {
    Get.put(SocketService(), permanent: true);
  }
}
