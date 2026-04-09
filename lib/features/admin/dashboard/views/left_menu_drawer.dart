import 'package:vfoods/features/admin/admin_payments/admin_payment.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/manual_bill.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/settings/settings.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import 'package:vfoods/features/admin/categories/views/categories.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/orders.dart';
import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import 'package:vfoods/features/admin/subscription/subscription.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/tables.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import '../../../../core/helpers/exports.dart';
import '../../settings/controller/admin_profile_controller.dart';
import '../../analytics/analytics.dart';

class LeftMenuDrawer extends GetWidget<DashboardController> {
  const LeftMenuDrawer({super.key});

  bool isMobile(BuildContext context) {
    return Helpers.isMobile; // <700px = Mobile
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Helpers.height,
      width: Helpers.isMobile ? 200 : 230,
      decoration: const BoxDecoration(
        color: Color(0xFF1F2937),
        boxShadow: [
          BoxShadow(
            color: AppColors.black33,
            blurRadius: 5,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Obx(() => SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                logo(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconRow(
                          Assets.svg.home.path,
                          AppStrings.dashboard.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.dashboard);
                            Get.offAll(() => const AdminDashboardScreen());
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.dashboard,
                        ),
                        iconRow(
                          Assets.svg.manual.path,
                          AppStrings.posBilling.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.pos);
                            _navigateToScreen(
                              const ManualBilling(),
                              binding: BindingsBuilder.put(
                                  () => ManualBillController()),
                            );
                          },
                          isSelected:
                              controller.selectedScreen() == HomeScreenType.pos,
                        ),
                        iconRow(
                          Assets.svg.categories.path,
                          AppStrings.categories.tr,
                          () {
                            controller
                                .selectedScreen(HomeScreenType.categories);
                            _navigateToScreen(const CategoriesScreen(),
                                binding: BindingsBuilder.put(
                                    () => CategoriesController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.categories,
                        ),
                        iconRow(
                          Assets.svg.tables.path,
                          AppStrings.tableHeader.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.tables);
                            _navigateToScreen(const TablesScreen(),
                                binding: BindingsBuilder.put(
                                    () => TablesController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.tables,
                        ),
                        iconRow(
                          Assets.svg.foodProducts.path,
                          AppStrings.menu.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.menu);
                            // Reset filters & initialized flag so MenuWidget
                            // always opens with a clean state
                            final menuCtrl = Get.find<AppMenuController>();
                            menuCtrl.resetFilters();
                            menuCtrl.menuScreenInitialized = false;
                            _navigateToScreen(const AdminMenuScreen());
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.menu,
                        ),
                        iconRow(
                          Assets.svg.order.path,
                          AppStrings.orderheader.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.order);
                            Get.find<AdminOrderController>()
                                .selectedStatus
                                .value = null;
                            Get.find<AdminOrderController>().fetchOrders();
                            _navigateToScreen(const OrdersScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminOrderController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.order,
                        ),
                        iconRow(
                          Assets.svg.payment.path,
                          AppStrings.payments.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.payments);
                            _navigateToScreen(const AdminPaymentScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminPaymentsController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.payments,
                        ),
                        iconRow(
                          Assets.svg.analytics.path,
                          AppStrings.analyticsheader.tr,
                          () {
                            controller.selectedScreen(HomeScreenType.analytics);
                            _navigateToScreen(const AnalyticsScreen(),
                                binding: BindingsBuilder.put(
                                    () => AnalyticsController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.analytics,
                        ),
                        iconRow(
                          Assets.svg.subscription.path,
                          AppStrings.subscriptionHeader.tr,
                          () {
                            controller
                                .selectedScreen(HomeScreenType.subscription);
                            _navigateToScreen(const SubscriptionScreen(),
                                binding: BindingsBuilder.put(
                                    () => SubscriptionController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.subscription,
                        ),
                        // iconRow(
                        //   isSelected: controller.selectedScreen() ==
                        //       HomeScreenType.feedback,
                        //   Assets.svg.feedback.path,
                        //   AppStrings.feedbackHeader.tr,
                        //   () {
                        //     controller.selectedScreen(HomeScreenType.feedback);
                        //     Get.to(() => const AdminFeedbackScreen(),
                        //         binding: BindingsBuilder.put(
                        //             () => AdminFeedbackController()));
                        //   },
                        // ),
                        iconRow(
                          Assets.svg.setting.path,
                          AppStrings.settings.tr,
                          () {
                            if (controller.selectedScreen() ==
                                HomeScreenType.settings) {
                              return;
                            }

                            controller.selectedScreen(HomeScreenType.settings);
                            _navigateToScreen(const SettingScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminProfileController()));
                          },
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.settings,
                        ),
                      ],
                    ),
                  ),
                ),
                // Language Selector

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1F2937), // Match styling
                    border: Border(top: BorderSide(color: Colors.white12)),
                  ),
                  child: Material(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        Get.find<AuthController>().logOut();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.logout_rounded,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              AppStrings.logout.tr,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }

  void _navigateToScreen(Widget screen, {Bindings? binding}) {
    final targetScreenType = controller.selectedScreen.value;

    // Reset stack to Dashboard (root)
    Get.offAll(() => const AdminDashboardScreen());

    // Re-set selection because offAll triggers disposal of previous screens
    // which might reset selectedScreen to dashboard in their .then() callbacks
    controller.selectedScreen(targetScreenType);

    // Push the new screen with a callback to reset selection on pop
    Get.to(() => screen, binding: binding)?.then((_) {
      if (Get.currentRoute == '/AdminDashboardScreen' ||
          Get.currentRoute.isEmpty) {
        controller.selectedScreen(HomeScreenType.dashboard);
      }
    });
  }

  Widget logo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.appName.tr,
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.appSubTitle.tr,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white54,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget iconRow(
    String icon,
    String text,
    Function() onTap, {
    bool isSelected = false,
    double size = 22,
  }) {
    return _DrawerMenuItem(
      icon: icon,
      text: text,
      onTap: () {
        if (Helpers.isMobile) {
          Get.back();
        }
        onTap();
      },
      isSelected: isSelected,
      size: size,
    );
  }
}

class _DrawerMenuItem extends StatefulWidget {
  final String icon;
  final String text;
  final Function() onTap;
  final bool isSelected;
  final double size;

  const _DrawerMenuItem({
    required this.icon,
    required this.text,
    required this.onTap,
    required this.isSelected,
    required this.size,
  });

  @override
  State<_DrawerMenuItem> createState() => _DrawerMenuItemState();
}

class _DrawerMenuItemState extends State<_DrawerMenuItem> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? AppColors.primary
                  : (isHovered
                      ? Colors.white.withOpacity(0.05)
                      : Colors.transparent),
              borderRadius: BorderRadius.circular(12),
              boxShadow: widget.isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : null,
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  widget.icon,
                  width: widget.size,
                  height: widget.size,
                  colorFilter: ColorFilter.mode(
                    widget.isSelected
                        ? Colors.white
                        : (isHovered ? Colors.white : const Color(0xFF9CA3AF)),
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: widget.isSelected
                          ? Colors.white
                          : (isHovered
                              ? Colors.white
                              : const Color(0xFF9CA3AF)),
                    ),
                  ),
                ),
                if (widget.isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
