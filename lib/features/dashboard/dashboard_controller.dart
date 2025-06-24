import 'package:vfoods/core/helpers/exports.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
  final AuthController authController = Get.find<AuthController>();
  var prmData;
  bool isUserMode = false;

  @override
  void onInit() {
    prmData = Uri.base.queryParameters['id'];
    isUserMode = const String.fromEnvironment('IS_ADMIN') == 'false';
    print("env: ${const String.fromEnvironment('IS_ADMIN')}");
    initializeController();

    super.onInit();
  }

  initializeController() {
    Get.put(SocketService(), permanent: true);
  }
}
