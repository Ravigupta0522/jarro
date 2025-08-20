import 'package:vfoods/features/jarro/jarro_home/widgets/card_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/notification_widgets.dart';

import '../../../helpers/exports.dart';

class UserHeaderWidget extends GetWidget<DashboardController> {
  const UserHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(10),
        color: AppColors.transparent,
        child: Row(
          children: [
            const CircleAvatar(
              backgroundImage: AssetImage('assets/icons/user.jpg'),
            ),
            horizontalSpace10,
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Welcome", style: f20RegularGrey),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                IconButton(
                  onPressed: () => Get.to(() => const NotificationScreen()),
                  color: AppColors.primary,
                  icon: const Icon(Icons.notifications_none),
                ),
                horizontalSpace10,
                // IconButton(
                //   onPressed: () => Get.to(() => const MyCartScreen()),
                //   icon: const Icon(Icons.shopping_cart_outlined,
                //       color: AppColors.primary),
                // ),
              ],
            )
          ],
        ));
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
      case HomeScreenType.inventory:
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
      // TODO:(ATIN) add other screen conditions
      default:
        text = "Not Defined";
    }
    return text;
  }
}
