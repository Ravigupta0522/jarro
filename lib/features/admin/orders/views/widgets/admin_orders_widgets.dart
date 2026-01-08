import 'package:blur/blur.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_card_widget.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_search_bar_widget.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_table_widget.dart';
import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import 'package:vfoods/features/admin/subscription/subscription.dart';

class AdminOrdersScreen extends GetView<AdminOrderController> {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final isSubscribed = authController.hasActiveSubscription;

      return Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            Column(
              children: [
                if (Helpers.isDesktop)
                  const AdminHeaderWidget(showBackButton: false),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        final counts = controller.orderCounts.value;
                        if (counts == null) return const SizedBox.shrink();
                        return orderMenuCard(counts);
                      }),
                      verticalSpace10,
                      const OrderSearchBarWidget(),
                      verticalSpace10,
                      table(),
                    ],
                  ),
                ),
              ],
            ),
            if (!isSubscribed) blurOverlay(),
          ],
        ),
        bottomNavigationBar: isSubscribed ? buildPagination() : null,
      );
    });
  }

  Widget blurOverlay() {
    return Positioned.fill(
      child: Stack(
        children: [
          // 🔹 Background Blur
          Blur(
            blur: 8,
            blurColor: AppColors.black,
            colorOpacity: 0.25,
            child: Container(color: AppColors.transparent),
          ),

          // 🔒 Center Dialog
          Center(
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔐 Icon Badge
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.subscriptions_outlined,
                      size: 48,
                      color: Colors.orange,
                    ),
                  ),

                  verticalSpace16,

                  // Title
                  const Text(
                    "Subscription Inactive",
                    style: f20BoldBlack,
                    textAlign: TextAlign.center,
                  ),

                  verticalSpace8,

                  // Message
                  const Text(
                    "Your subscription is currently inactive.\n"
                    "Please activate your plan to continue using all features.\n"
                    "Contact our support team.",
                    style: f14RegularGrey,
                    textAlign: TextAlign.center,
                  ),

                  verticalSpace16,
                  const Divider(height: 1),
                  verticalSpace16,

                  // Company Info
                  Column(
                    children: [
                      const Text(
                        AppStrings.companyName,
                        style: f16BoldBlack,
                      ),
                      verticalSpace4,
                      const Text(
                        AppStrings.companyContact,
                        style: f14RegularGrey,
                      ),
                    ],
                  ),

                  verticalSpace20,

                  // 👉 CTA BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Get.to(() => const SubscriptionScreen(),
                            binding: BindingsBuilder.put(
                                () => SubscriptionController()));
                      },
                      child: const Text(
                        "View Subscription Plans",
                        style: f15BoldWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 🚫 Block all interactions behind overlay
          const Positioned.fill(
            child: AbsorbPointer(),
          ),
        ],
      ),
    );
  }

  // ------------------ REMAINING YOUR EXISTING CODE -------------------
  Expanded table() {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const OrderTable(),
            verticalSpace20,
          ],
        ),
      ),
    );
  }

  Widget buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage(),
        currentPage: controller.currentPage(),
        totalItem: controller.totalItem(),
        limit: controller.limit(),
        onPageChanged: (page) {
          controller.currentPage(page);
          controller.fetchOrders();
        },
      );
    });
  }

  Widget orderMenuCard(Counts counts) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Row(
          children: [
            OrderCard(
              title: OrderStatus.pending.label,
              count: counts.pending.toString(),
              icon: Icons.access_time,
              color: Colors.purple.shade100,
            ),
            const SizedBox(width: 16),
            OrderCard(
              title: OrderStatus.preparing.label,
              count: counts.preparing.toString(),
              icon: Icons.remove_circle_outline,
              color: Colors.yellow.shade100,
            ),
            const SizedBox(width: 16),
            OrderCard(
              title: OrderStatus.ready.label,
              count: counts.ready.toString(),
              icon: Icons.local_dining_outlined,
              color: Colors.orange.shade100,
            ),
            const SizedBox(width: 16),
            OrderCard(
              title: OrderStatus.delivered.label,
              count: counts.delivered.toString(),
              icon: Icons.delivery_dining,
              color: Colors.blue.shade100,
            ),
            const SizedBox(width: 16),
            OrderCard(
              title: OrderStatus.completed.label,
              count: counts.completed.toString(),
              icon: Icons.check_circle_outline,
              color: Colors.green.shade100,
            ),
            const SizedBox(width: 16),
            OrderCard(
              title: OrderStatus.cancelled.label,
              count: counts.cancelled.toString(),
              icon: Icons.cancel_outlined,
              color: Colors.red.shade100,
            ),
          ],
        ),
      ),
    );
  }
}
