import '../../../../core/helpers/exports.dart';

class LeftMenuDrawer extends GetWidget<DashboardController> {
  const LeftMenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Helpers.height,
      decoration: const BoxDecoration(color: AppColors.white, boxShadow: [
        BoxShadow(
          color: AppColors.black,
        )
      ]),
      width: 200,
      child: Obx(() => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                logo(),
                const SizedBox(
                  height: 15,
                ),
                iconRow(
                  isSelected:
                      controller.selectedScreen() == HomeScreenType.dashboard,
                  Assets.svg.home.path,
                  AppStrings.dashboard,
                  () {
                    controller.selectedScreen(HomeScreenType.dashboard);
                    Get.to(() => const DashboardScreen());
                  },
                ),
                iconRow(
                  isSelected:
                      controller.selectedScreen() == HomeScreenType.inventory,
                  Assets.svg.home.path,
                  AppStrings.products,
                  () {
                    controller.selectedScreen(HomeScreenType.inventory);
                    Get.to(() => const InventoryScreen());
                  },
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.accounts,
                  () {},
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.investments,
                  () {},
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.creditcard,
                  () {},
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.loans,
                  () {},
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.services,
                  () {},
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.myprivileges,
                  () {},
                ),
                iconRow(
                  Assets.svg.home.path,
                  AppStrings.settings,
                  () {},
                ),
              ],
            ),
          )),
    );
  }

  Padding logo() {
    return const Padding(
      padding: EdgeInsets.only(left: 15, top: 10),
      child: Text(
        AppStrings.logo,
        style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget iconRow(String icon, String text, Function() onTap,
      {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: isSelected ? AppColors.primary : null,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Row(
            children: [
              SvgPicture.asset(
                icon,
                color: isSelected ? AppColors.white : null,
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: Text(
                  text,
                  style: isSelected ? f16SemiBoldWhite : f16BoldBoldGrey,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
