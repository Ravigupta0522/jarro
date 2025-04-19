import '../../helpers/exports.dart';

class TopHeaderWidget extends GetWidget<DashboardController> {
  const TopHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.white,
      child: Row(
        children: [
          Obx(() => Text(
                getHeaderText(),
                style: f16BoldBoldGrey,
              )),
          Expanded(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(
                Icons.notifications,
                color: AppColors.primary,
              ),
              horizontalSpace10,
              const Icon(
                Icons.person,
                color: AppColors.primary,
              ),
              horizontalSpace10,
              InkWell(
                onTap: () {
                  Get.find<AuthController>().logOut();
                },
                child: const Icon(
                  Icons.logout,
                  color: AppColors.primary,
                ),
              ),
            ],
          ))
        ],
      ),
    );
  }

  String getHeaderText() {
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
      // TODO:(ATIN) add other screen conditions
      default:
        text = "Not Defined";
    }
    return text;
  }
}
