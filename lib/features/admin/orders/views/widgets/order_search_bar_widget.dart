import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

class OrderSearchBarWidget extends GetView<AdminOrderController> {
  const OrderSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Row(
        children: [
          // 🔹 Search Bar
          const Expanded(
            child: SizedBox(
              height: 40,
              child: AppTextField(
                suffixIcon: Icons.search,
                hintText: AppStrings.textfieldtext,
              ),
            ),
          ),

          horizontalSpace10,

          // 🔹 Status filter
          PopupMenuButton<String>(
            onSelected: (value) {
              controller.selectedStatusFilter.value = value;
              controller.fetchOrders();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: "All Status",
                child: Text("All Status", style: f14RegularGrey),
              ),
              ...controller.statusList.map(
                (status) => PopupMenuItem(
                  value: status.stringValue,
                  child: Text(status.stringValue, style: f14RegularGrey),
                ),
              ),
            ],
            child: OutlinedButton.icon(
              icon: const Icon(Icons.filter_alt, size: 18),
              label: Text(
                controller.selectedStatusFilter.value.isEmpty
                    ? "Filter by Status"
                    : controller.selectedStatusFilter.value,
                style: f14RegularBlack,
              ),
              onPressed: null,
            ),
          ),

          horizontalSpace10,

          // 🔹 Date filter
          PopupMenuButton<String>(
            onSelected: (value) {
              controller.selectedDateFilter.value = value;
              controller.fetchOrders();
            },
            itemBuilder: (context) => [
              ...["Today", "This Week", "This Month"].map(
                (e) => PopupMenuItem(
                  value: e,
                  child: Text(e, style: f14RegularGrey),
                ),
              ),
            ],
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                controller.selectedDateFilter.value.isEmpty
                    ? "Filter by Date"
                    : controller.selectedDateFilter.value,
                style: f14RegularBlack,
              ),
              onPressed: null,
            ),
          )
        ],
      );
    });
  }
}
