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
                // Language Selector
                _buildLanguageSelector(),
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
                        AuthController().logOut();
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
                              AppStrings.logout,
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
                AppStrings.appName,
                style: TextStyle(
                  fontFamily: GoogleFonts.dmSans().fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                AppStrings.appSubTitle,
                style: TextStyle(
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

  Widget _buildLanguageSelector() {
    final storage = Get.find<StorageService>();
    final currentLanguage = storage.languageCode;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Language",
            style: f12BoldWhite.copyWith(
              color: AppColors.grey300,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _languageOption(
                  label: "English",
                  code: "en",
                  isSelected: currentLanguage == "en",
                  onTap: () {
                    storage.setLanguageCode("en");
                    Get.updateLocale(const Locale('en', 'US'));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _languageOption(
                  label: "हिंदी",
                  code: "hi",
                  isSelected: currentLanguage == "hi",
                  onTap: () {
                    storage.setLanguageCode("hi");
                    Get.updateLocale(const Locale('hi', 'IN'));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _languageOption({
    required String label,
    required String code,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color:
                isSelected ? AppColors.primary : Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: f12BoldWhite.copyWith(
              color: isSelected ? AppColors.white : AppColors.grey300,
              fontSize: 12,
            ),
          ),
        ),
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
