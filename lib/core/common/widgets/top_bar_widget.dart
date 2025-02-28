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
          CircleAvatar(
            child: Assets.svg.notification.svg(),
          ),
          CircleAvatar(
            child: Assets.svg.notification.svg(),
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
