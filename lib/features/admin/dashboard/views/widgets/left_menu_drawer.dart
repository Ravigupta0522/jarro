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
import '../../../../../core/helpers/exports.dart';
import '../../../settings/controller/admin_profile_controller.dart';
import '../../../analytics/analytics.dart';

class LeftMenuDrawer extends GetWidget<DashboardController> {
  const LeftMenuDrawer({super.key});

  bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600; // <600px = Mobile
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Helpers.height,
      width: 200,
      decoration: const BoxDecoration(
        color: AppColors.white,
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
                // Top logo
                logo(),
                verticalSpace10,

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.dashboard,
                          Assets.svg.home.path,
                          AppStrings.dashboard,
                          () {
                            controller.selectedScreen(HomeScreenType.dashboard);
                            Get.offAll(() => const AdminDashboardScreen());
                          },
                        ),
                        iconRow(
                          isSelected:
                              controller.selectedScreen() == HomeScreenType.pos,
                          Assets.svg.manual.path,
                          AppStrings.posBilling,
                          () {
                            controller.selectedScreen(HomeScreenType.pos);
                            Get.offAll(
                              () => const ManualBilling(),
                              binding: BindingsBuilder.put(
                                  () => ManualBillController()),
                            );
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.categories,
                          Assets.svg.categories.path,
                          AppStrings.categories,
                          () {
                            controller
                                .selectedScreen(HomeScreenType.categories);
                            Get.offAll(() => const CategoriesScreen(),
                                binding: BindingsBuilder.put(
                                    () => CategoriesController()));
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.tables,
                          Assets.svg.tables.path,
                          AppStrings.tableHeader,
                          () {
                            controller.selectedScreen(HomeScreenType.tables);
                            Get.offAll(() => const TablesScreen(),
                                binding: BindingsBuilder.put(
                                    () => TablesController()));
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.menu,
                          Assets.svg.foodProducts.path,
                          AppStrings.menu,
                          () {
                            controller.selectedScreen(HomeScreenType.menu);
                            Get.offAll(() => const AdminMenuScreen());
                            Get.find<AppMenuController>()
                                .getMenuList(showLoader: false);
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.order,
                          Assets.svg.order.path,
                          AppStrings.orderheader,
                          () {
                            controller.selectedScreen(HomeScreenType.order);
                            Get.find<AdminOrderController>()
                                .selectedStatus
                                .value = null;
                            Get.find<AdminOrderController>().fetchOrders();
                            Get.offAll(() => const OrdersScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminOrderController()));
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.payments,
                          Assets.svg.payment.path,
                          AppStrings.payments,
                          () {
                            controller.selectedScreen(HomeScreenType.payments);
                            Get.offAll(() => const AdminPaymentScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminPaymentsController()));
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.analytics,
                          Assets.svg.analytics.path,
                          AppStrings.analyticsheader,
                          () {
                            controller.selectedScreen(HomeScreenType.analytics);
                            Get.offAll(() => const AnalyticsScreen(),
                                binding: BindingsBuilder.put(
                                    () => AnalyticsController()));
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.subscription,
                          Assets.svg.subscription.path,
                          AppStrings.subscriptionHeader,
                          () {
                            controller
                                .selectedScreen(HomeScreenType.subscription);
                            Get.offAll(() => const SubscriptionScreen(),
                                binding: BindingsBuilder.put(
                                    () => SubscriptionController()));
                          },
                        ),
                        // iconRow(
                        //   isSelected: controller.selectedScreen() ==
                        //       HomeScreenType.feedback,
                        //   Assets.svg.feedback.path,
                        //   AppStrings.feedbackHeader,
                        //   () {
                        //     controller.selectedScreen(HomeScreenType.feedback);
                        //     Get.offAll(() => const AdminFeedbackScreen(),
                        //         binding: BindingsBuilder.put(
                        //             () => AdminFeedbackController()));
                        //   },
                        // ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.settings,
                          Assets.svg.setting.path,
                          AppStrings.settings,
                          () {
                            controller.selectedScreen(HomeScreenType.settings);
                            Get.offAll(() => const SettingScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminProfileController()));
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  // margin: const EdgeInsets.symmetric(vertical: 10),
                  child: RoundedButton(
                    onPressed: () {
                      AuthController().logOut();
                    },
                    text: "   Logout",
                    buttonTextStyle: f16BoldWhite,
                    height: 50,
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    prefix: const Icon(Icons.logout, color: AppColors.white),
                    borderRadius: 0,
                    width: double.infinity,
                  ),
                ),
              ],
            ),
          )),
    );
  }

  InkWell logo() {
    return InkWell(
      onTap: () {
        controller.selectedScreen(HomeScreenType.dashboard);
        Get.offAll(() => const AdminDashboardScreen());
      },
      child: const Padding(
        padding: EdgeInsets.only(left: 15, top: 10),
        child: Text(AppStrings.logo, style: f30BoldBlack),
      ),
    );
  }

  Widget iconRow(
    String icon,
    String text,
    Function() onTap, {
    bool isSelected = false,
    double size = 27,
  }) {
    return _DrawerMenuItem(
      icon: icon,
      text: text,
      onTap: onTap,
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
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final shouldShowHoverEffect = !widget.isSelected && _isHovering;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: shouldShowHoverEffect
              ? (Matrix4.identity()..translate(4.0, 0.0, 0.0))
              : Matrix4.identity(),
          child: InkWell(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              color: widget.isSelected
                  ? AppColors.primary
                  : (shouldShowHoverEffect
                      ? AppColors.primary.withOpacity(0.1)
                      : null),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: widget.size,
                    height: widget.size,
                    child: SvgPicture.asset(
                      widget.icon,
                      width: widget.size,
                      height: widget.size,
                      fit: BoxFit.contain,
                      colorFilter: widget.isSelected
                          ? const ColorFilter.mode(
                              AppColors.white, BlendMode.srcIn)
                          : (shouldShowHoverEffect
                              ? const ColorFilter.mode(
                                  AppColors.primary, BlendMode.srcIn)
                              : null),
                    ),
                  ),
                  horizontalSpace10,
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: widget.isSelected
                          ? f16SemiBoldWhite
                          : (shouldShowHoverEffect
                              ? f16BoldGrey.copyWith(color: AppColors.primary)
                              : f16BoldGrey),
                      child: Text(widget.text),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
