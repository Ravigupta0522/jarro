import 'package:flutter/foundation.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
  final AuthController authController = Get.find<AuthController>();
  String? prmData;

  @override
  void onInit() {
    if (!kDebugMode) {
      prmData = Uri.base.queryParameters['data'];
    } else {
      // comment this line to open admin panel
      // prmData = '747157090561874529127951';
    }
    initializeController();

    super.onInit();
  }

  initializeController() {
    if (prmData == null) Get.put(SocketService(), permanent: true);
  }
}
