import 'package:vfoods/core/common/widgets/top_appbar_widgets/profile_icon.dart';
import 'package:vfoods/core/common/widgets/notification_icon_with_badge.dart';

import '../../../helpers/exports.dart';

class AdminHeaderWidget extends GetWidget<DashboardController> {
  const AdminHeaderWidget({super.key, this.showBackButton});
  final bool? showBackButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.white,
      child: Row(
        children: [
          // Back button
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
                    alignment: Alignment.center,
                    padding: Helpers.isMobile
                        ? const EdgeInsets.all(12)
                        : const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          isHovered ? Colors.grey.shade100 : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    transform: isHovered && !Helpers.isMobile
                        ? (Matrix4.identity()..scale(1.1))
                        : Matrix4.identity(),
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.primary,
                      size: Helpers.isMobile ? 20 : 24,
                    ),
                  );
                },
              ),
            ),
            if (!Helpers.isMobile) horizontalSpace12,
          ],
          Expanded(
            child: Obx(() => Text(
                  getHeaderText(),
                  style: f16BoldGrey,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                )),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              NotificationIconWithBadge(
                enableNavigation: false,
                showBadge: false,
              ),
              AppBarProfileIcon(),
            ],
          )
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
      case HomeScreenType.pos:
        text = AppStrings.posBilling;
        break;
      case HomeScreenType.inventory:
        text = AppStrings.inventory;
        break;
      case HomeScreenType.feedback:
        text = AppStrings.feedbackHeader;
        break;
      case HomeScreenType.subscription:
        text = AppStrings.subscribedHeader;
        break;
      case HomeScreenType.analytics:
        text = AppStrings.analyticsheader;
        break;
      case HomeScreenType.payments:
        text = AppStrings.paymentsHeader;
        break;
      case HomeScreenType.settings:
        text = AppStrings.settingsHeader;
        break;

      default:
        text = "Not Defined";
    }
    return text;
  }

  bool _shouldShowBackButton() {
    if (showBackButton != null) return showBackButton!;

    final currentRoute = Get.currentRoute;

    // List of main navigation routes where back button should NOT show
    final mainRoutes = [
      '/AdminDashboardScreen',
      '/ManualBillingTableScreen',
      '/OrdersScreen',
      '/MenuScreen',
      '/TablesScreen',
      '/CategoriesScreen',
      '/SubscriptionScreen',
      '/AnalyticsScreen',
      '/PaymentsScreen',
      '/SettingsScreen',
      '/home',
      '/',
    ];

    return !mainRoutes.contains(currentRoute);
  }
}
