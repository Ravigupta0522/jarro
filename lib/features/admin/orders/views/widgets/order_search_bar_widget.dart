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
                  controller.selectedStatus.value = null;
                  _focusNode.unfocus();
                  controller.fetchOrders();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: "All Status",
                    child: Text("All", style: f14RegularGrey),
                  ),
                  ...controller.statusList.map(
                    (status) => PopupMenuItem(
                      value: status.stringValue,
                      child: Text(status.stringValue.capitalizeFirstLetter(),
                          style: f14RegularGrey),
                    ),
                  ),
                ],
                child: Container(
                  height: Helpers.isMobile ? 36 : 40,
                  padding: EdgeInsets.symmetric(
                    horizontal: Helpers.isMobile ? 8 : 12,
                    vertical: Helpers.isMobile ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary),
                    borderRadius:
                        BorderRadius.circular(Helpers.isMobile ? 6 : 8),
                    color: AppColors.white,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.filter_alt,
                          size: Helpers.isMobile ? 16 : 18,
                          color: AppColors.primary),
                      SizedBox(width: Helpers.isMobile ? 6 : 8),
                      Text(
                        controller.selectedStatusFilter.value.isEmpty ||
                                controller.selectedStatusFilter.value ==
                                    "All Status"
                            ? "All Status"
                            : controller.selectedStatusFilter.value
                                .capitalizeFirstLetter(),
                        style: Helpers.isMobile
                            ? f12RegularBlack
                            : f14RegularBlack,
                      ),
                      SizedBox(width: Helpers.isMobile ? 3 : 4),
                      Icon(Icons.arrow_drop_down,
                          size: Helpers.isMobile ? 18 : 20,
                          color: AppColors.primary),
                    ],
                  ),
                ),
              )),

          horizontalSpace10,

          // Date filter with calendar picker
          Obx(() => GestureDetector(
                onTap: () async {
                  _focusNode.unfocus();

                  // If date is already selected, clear it
                  if (controller.selectedDateFilter.value.isNotEmpty) {
                    controller.selectedDateFilter.value = "";
                    controller.fetchOrders();
                    return;
                  }

                  // Otherwise show calendar picker
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: AppColors.primary,
                            onPrimary: AppColors.white,
                            onSurface: AppColors.black,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedDate != null) {
                    // Format the date as needed
                    final formattedDate =
                        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                    controller.selectedDateFilter.value = formattedDate;
                    controller.fetchOrders();
                  }
                },
                child: Container(
                  height: Helpers.isMobile ? 36 : 40,
                  padding: EdgeInsets.symmetric(
                    horizontal: Helpers.isMobile ? 8 : 12,
                    vertical: Helpers.isMobile ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary),
                    borderRadius:
                        BorderRadius.circular(Helpers.isMobile ? 6 : 8),
                    color: AppColors.white,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today,
                          size: Helpers.isMobile ? 16 : 18,
                          color: AppColors.primary),
                      SizedBox(width: Helpers.isMobile ? 6 : 8),
                      Text(
                        controller.selectedDateFilter.value.isEmpty
                            ? "Date"
                            : controller.selectedDateFilter.value,
                        style: Helpers.isMobile
                            ? f12RegularBlack
                            : f14RegularBlack,
                      ),
                      SizedBox(width: Helpers.isMobile ? 3 : 4),
                      Icon(Icons.arrow_drop_down,
                          size: Helpers.isMobile ? 18 : 20,
                          color: AppColors.primary),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
