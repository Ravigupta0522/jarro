import 'package:vfoods/core/common/widgets/top_appbar_widgets/profile_icon.dart';

import '../../../helpers/exports.dart';

class AdminHeaderWidget extends GetWidget<DashboardController> {
  const AdminHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.white,
      child: Row(
        children: [
          Obx(() => Text(
                getHeaderText(),
                style: f16BoldGrey,
              )),
          const Expanded(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                Icons.notifications,
                color: AppColors.primary,
              ),
              AppBarProfileIcon(),
            ],
          ))
        ],
      ),
    );
  }

  String getHeaderText() {
    if (Helpers.isDesktop && controller.authController.user() != null) {
      return 'Welcome ${controller.authController.user()?.email ?? ''}';
    }

    String text = '';
    switch (controller.selectedScreen()) {
      case HomeScreenType.dashboard:
        text = AppStrings.dashboard;
        break;

      case HomeScreenType.categories:
        text = AppStrings.categories;
        break;
      case HomeScreenType.tables:
        text = AppStrings.tables;
        break;
      case HomeScreenType.menu:
        text = AppStrings.menu;
        break;
      case HomeScreenType.order:
        text = AppStrings.orderheader;
        break;
      case HomeScreenType.subscription:
        text = AppStrings.subscribedHeader;
        break;
      case HomeScreenType.analytics:
        text = AppStrings.analyticsheader;
        break;
      case HomeScreenType.settings:
        text = AppStrings.settingsHeader;
        break;

      default:
        text = "Not Defined";
    }
    return text;
  }
}
