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
import 'drawer_menu_item.dart';
import 'drawer_logo.dart';
import 'drawer_logout_button.dart';

class LeftMenuDrawer extends GetWidget<DashboardController> {
  const LeftMenuDrawer({super.key});

  bool isMobile(BuildContext context) {
    return Helpers.isMobile; // <700px = Mobile
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Helpers.height,
      width: 200,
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
                            Get.find<AppMenuController>().getCategoryList();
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
                            if (controller.selectedScreen() ==
                                HomeScreenType.settings) {
                              if (isMobile(context)) {
                                Get.back();
                              }
                              return;
                            }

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
                const DrawerLogoutButton(),
              ],
            ),
          )),
    );
  }

  Widget logo() {
    return const DrawerLogo();
  }

  Widget iconRow(
    String icon,
    String text,
    Function() onTap, {
    bool isSelected = false,
    double size = 27,
  }) {
    return DrawerMenuItem(
      icon: icon,
      text: text,
      onTap: onTap,
      isSelected: isSelected,
      size: size,
    );
  }
}
