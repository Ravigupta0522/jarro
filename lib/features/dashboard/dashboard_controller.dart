import 'package:vfoods/core/helpers/exports.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
  final AuthController authController = Get.find<AuthController>();
  String? prmData;

  @override
  void onInit() {
    prmData = Uri.base.queryParameters['data'];
    initializeController();

    super.onInit();
  }

  initializeController() {
    Get.put(SocketService(), permanent: true);
  }
}
