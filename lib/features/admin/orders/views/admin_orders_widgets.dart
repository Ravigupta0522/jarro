import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/blur_overlay_dailog.dart';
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
        body: LayoutBuilder(builder: (context, constraints) {
          return Stack(
            children: [
              Column(
                children: [
                  Helpers.isDesktop
                      ? const AdminHeaderWidget(showBackButton: false)
                      : const SizedBox.shrink(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status cards hidden on mobile to save screen space
                        if (!Helpers.isMobile)
                          Obx(() {
                            final counts = controller.orderCounts.value;
                            if (counts == null) return const SizedBox.shrink();
                            return orderMenuCard(counts);
                          }),
                        Helpers.isMobile ? verticalSpace5 : verticalSpace10,
                        const OrderSearchBarWidget(),
                        Helpers.isMobile ? verticalSpace5 : verticalSpace10,
                        table(),
                      ],
                    ),
                  ),
                ],
              ),
              if (!isSubscribed) blurOverlay(),
            ],
          );
        }),
        bottomNavigationBar: isSubscribed ? buildPagination() : null,
      );
    });
  }

  // ------------------ REMAINING YOUR EXISTING CODE -------------------
  Expanded table() {
    return Expanded(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          child: Column(
            children: [
              const OrderTable(),
              verticalSpace20,
            ],
          ),
        );
      }),
    );
  }

  Widget buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage(),
        currentPage: controller.currentPage(),
        totalItem: controller.totalItem(),
        limit: controller.limit(),
        itemName: 'orders',
        onPageChanged: (page) {
          controller.currentPage(page);
          controller.fetchOrders();
        },
      );
    });
  }
}
