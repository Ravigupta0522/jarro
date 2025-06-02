import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/socket_service.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
  final AuthController authController = Get.find<AuthController>();

  @override
  void onInit() {
    initializeController();
    super.onInit();
  }

  initializeController() {
    Get.put(SocketService(), permanent: true);
  }
}
