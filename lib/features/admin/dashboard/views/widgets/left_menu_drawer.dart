import 'package:vfoods/features/admin/feedback/views/admin_feedback.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/manual_bill.dart';
import 'package:vfoods/features/admin/settings/settings.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import 'package:vfoods/features/admin/categories/views/categories.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/orders.dart';
import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import 'package:vfoods/features/admin/subscription/subscription.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/tables.dart';
import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/admin_payments.dart';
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
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.manualBill,
                          Assets.svg.manual.path,
                          AppStrings.manualBill,
                          () {
                            controller
                                .selectedScreen(HomeScreenType.manualBill);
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
                          size: 24,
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
                        _buildFeedbackRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.feedback,
                          onTap: () {
                            controller.selectedScreen(HomeScreenType.feedback);
                            Get.offAll(() => const AdminFeedbackScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminFeedbackController()));
                          },
                        ),
                        iconRow(
                          isSelected: controller.selectedScreen() ==
                              HomeScreenType.payments,
                          Assets.svg.order.path,
                          AppStrings.payments,
                          () {
                            controller.selectedScreen(HomeScreenType.payments);
                            Get.offAll(() => const AdminPaymentsScreen(),
                                binding: BindingsBuilder.put(
                                    () => AdminPaymentsController()));
                          },
                        ),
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
    double size = 30,
  }) {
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
                width: size,
                height: size,
                colorFilter: isSelected
                    ? const ColorFilter.mode(AppColors.white, BlendMode.srcIn)
                    : null,
              ),
              horizontalSpace10,
              Expanded(
                child: Text(
                  text,
                  style: isSelected ? f16SemiBoldWhite : f16BoldGrey,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackRow({
    required bool isSelected,
    required Function() onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: isSelected ? AppColors.primary : null,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 30,
                color: isSelected ? AppColors.white : AppColors.grey600,
              ),
              horizontalSpace10,
              Expanded(
                child: Text(
                  'Feedback',
                  style: isSelected ? f16SemiBoldWhite : f16BoldGrey,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
