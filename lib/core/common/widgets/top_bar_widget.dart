import '../../helpers/exports.dart';

class TopHeaderWidget extends GetWidget<DashboardController> {
  const TopHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.white,
      child: Row(
        children: [
          Obx(() => Text(
                getHeaderText(),
                style: f16BoldBoldGrey,
              )),
          const Spacer(),
          const CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Icon(
              Icons.notifications,
              color: AppColors.white,
            ),
          ),
          const SizedBox(
            width: 10,
          ),
          const CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(
                Icons.person,
                color: AppColors.white,
              ),
            ),
          ),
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
      case HomeScreenType.dashboard:
        text = AppStrings.dashboard;
        break;
      // TODO:(ATIN) add other screen conditions
      default:
        text = "Not Defined";
    }
    return text;
  }
}
