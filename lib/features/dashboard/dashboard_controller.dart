import 'package:vfoods/core/helpers/exports.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
}
