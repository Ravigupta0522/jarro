import 'package:vfoods/core/common/widgets/top_appbar_widgets/profile_icon.dart';

import '../../../helpers/exports.dart';

class AdminHeaderWidget extends GetWidget<DashboardController> {
  const AdminHeaderWidget(
      {super.key, this.showBackButton, this.isMobile = false});
  final bool? showBackButton;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Row(
        children: [
          if (_shouldShowBackButton()) ...[
            InkWell(
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  Get.back();
                }
              },
              child: Container(
                padding: const EdgeInsets.only(right: 12),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
          ],
          Expanded(
            child: Obx(() => Text(
                  getHeaderText(),
                  style: f16BoldPrimary,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                )),
          ),
          const AppBarProfileIcon()
        ],
      );
    }

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      child: Container(
        height: 60, // Fixed height
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: AppColors.white,
        child: Row(
          children: [
            // Menu button to open drawer
            Builder(
              builder: (context) => HoverWidget(
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                builder: (isHovered) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 36,
                    width: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isHovered
                          ? AppColors.primary.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            // Back button - fixed size to not affect header height
            if (_shouldShowBackButton()) ...[
              Builder(
                builder: (context) => HoverWidget(
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Get.back();
                    }
                  },
                  builder: (isHovered) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 32,
                      width: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isHovered
                            ? Colors.grey.shade100
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    );
                  },
                ),
              ),
              horizontalSpace8,
            ],
            Expanded(
              child: Obx(() {
                final authController = Get.find<AuthController>();
                if (Helpers.isDesktop &&
                    authController.restaurant.value != null) {
                  return Row(
                    children: [
                      const Icon(
                        Icons.restaurant_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      horizontalSpace10,
                      Flexible(
                        child: Text(
                          authController.restaurant.value?.name?.capitalize ??
                              '',
                          style: GoogleFonts.dancingScript(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  );
                }
                return Text(
                  getHeaderText(),
                  style: f16BoldBlack,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                );
              }),
            ),
            const AppBarProfileIcon()
          ],
        ),
      ),
    );
  }

  String getHeaderText() {
    final authController = Get.find<AuthController>();
    if (Helpers.isDesktop && authController.restaurant.value != null) {
      return authController.restaurant.value?.name?.capitalize ?? '';
    }

    String text = '';
    switch (controller.selectedScreen()) {
      case HomeScreenType.dashboard:
        text = AppStrings.dashboard.tr;
        break;

      case HomeScreenType.categories:
        text = AppStrings.categories.tr;
        break;
      case HomeScreenType.tables:
        text = AppStrings.tables.tr;
        break;
      case HomeScreenType.menu:
        text = AppStrings.menu.tr;
        break;
      case HomeScreenType.order:
        text = AppStrings.orderheader.tr;
        break;
      case HomeScreenType.pos:
        text = AppStrings.posBilling.tr;
        break;
      case HomeScreenType.inventory:
        text = AppStrings.inventory.tr;
        break;
      case HomeScreenType.feedback:
        text = AppStrings.feedbackHeader.tr;
        break;
      case HomeScreenType.subscription:
        text = AppStrings.subscribedHeader.tr;
        break;
      case HomeScreenType.analytics:
        text = AppStrings.analyticsheader.tr;
        break;
      case HomeScreenType.payments:
        text = AppStrings.paymentsHeader.tr;
        break;
      case HomeScreenType.settings:
        text = AppStrings.settingsHeader.tr;
        break;

      default:
        text = "Not Defined";
    }
    return text;
  }

  bool _shouldShowBackButton() {
    if (showBackButton != null) return showBackButton!;

    final currentRoute = Get.currentRoute.split('?').first;

    return !AppConstants.mainRoutes.contains(currentRoute);
  }
}
