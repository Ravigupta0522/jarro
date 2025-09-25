import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

class OrderSearchBarWidget extends GetView<AdminOrderController> {
  OrderSearchBarWidget({super.key});
  final FocusNode _focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: AppTextField(
                focusNode: _focusNode,
                suffixIcon: Icons.search,
                hintText: AppStrings.textfieldtext,
              ),
            ),
          ),
          horizontalSpace10,

          Obx(() => PopupMenuButton<String>(
                onSelected: (value) {
                  controller.selectedStatusFilter.value = value;
                  _focusNode.unfocus();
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
              )),

          horizontalSpace10,

          // 🔹 Date filter
          Obx(() => PopupMenuButton<String>(
                onSelected: (value) {
                  controller.selectedDateFilter.value = value;
                  _focusNode.unfocus(); // hide keyboard on date change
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
              )),
        ],
      ),
    );
  }
}
