import 'package:blur/blur.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_card_widget.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_search_bar_widget.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_table_widget.dart';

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
          Blur(
            blur: 8,
            blurColor: AppColors.black,
            colorOpacity: 0.2,
            child: Container(
              color: AppColors.transparent,
            ),
          ),

          Center(
            child: Container(
              padding: const EdgeInsets.all(22),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline,
                      size: 55, color: Colors.redAccent),
                  verticalSpace12,
                  const Text(
                    AppStrings.subscriptionExpired,
                    style: f20BoldBlack,
                    textAlign: TextAlign.center,
                  ),
                  verticalSpace10,
                  const Text(
                    AppStrings.pleaseBuyPlan,
                    style: f15RegularBlack,
                    textAlign: TextAlign.center,
                  ),
                  verticalSpace15,
                  PrimaryButton(
                    onPressed: () {},
                    text: "Buy Plan",
                  )
                ],
              ),
            ),
          ),

          // 🔐 3. Block all taps
          const Positioned.fill(
            child: AbsorbPointer(),
          )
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
