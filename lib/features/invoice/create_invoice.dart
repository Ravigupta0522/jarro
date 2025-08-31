import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/invoice/controller/invoice_controller.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';

class CreateInvoiceScreen extends GetView<InvoiceController> {
  const CreateInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final adminOrderCtrl = Get.find<AdminOrderController>();
    final order = adminOrderCtrl.selectedOrder.value;

    if (order == null) {
      return AppScaffold(
        body: const Center(child: Text(AppStrings.noOrderSelected)),
      );
    }

    controller.initControllers(order);

    return AppScaffold(
      backgroundColor: Colors.grey.shade100,
      body: Obx(
        () => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: AbsorbPointer(
                absorbing: controller.loading.value,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔹 Header Section
                    _buildHeader(),

                    // 🔹 Invoice & Order Info
                    _buildOrderInfo(order),

                    verticalSpace12,

                    // 🔹 User TextFields
                    _buildUserFields(),

                    verticalSpace10,

                    // 🔹 Table Info
                    _buildTableFields(order),

                    verticalSpace12,

                    // 🔹 Items List
                    _buildItemHeader(),
                    _buildItemList(order),

                    verticalSpace20,

                    // 🔹 Charges Section
                    _buildCharges(order),

                    Divider(
                      thickness: 1.2,
                      color: Colors.grey.shade300,
                    ),
                    verticalSpace30,
                    // 🔹 Create Button
                    Align(
                        alignment: Alignment.center,
                        child: _buildCreateInvoiceButton(order)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔹 Header Section
  Widget _buildHeader() {
    return Column(
      children: [
        const Center(
          child: Column(
            children: [
              Text(AppStrings.restaurantName, style: f20BoldBlack),
              SizedBox(height: 4),
              Text(AppStrings.taxInvoice, style: f16BoldBoldGrey),
            ],
          ),
        ),
        Text(
            "${AppStrings.date}: ${DateTime.now().toLocal().toString().split(' ')[0]}"),
        const Divider(thickness: 1.2),
      ],
    );
  }

  // 🔹 Invoice & Order Info
  Widget _buildOrderInfo(order) {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            textEditingController:
                TextEditingController(text: order.orderNumber ?? ''),
            titleText: AppStrings.orderNo,
            readOnly: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppTextField(
            textEditingController: TextEditingController(
                text: "INV-${order.id?.substring(0, 5) ?? ''}"),
            titleText: AppStrings.invoiceId,
            readOnly: true,
          ),
        ),
      ],
    );
  }

  // 🔹 User TextFields
  Widget _buildUserFields() {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            textEditingController: controller.userNameCtrl,
            titleText: AppStrings.customerName,
          ),
        ),
        horizontalSpace12,
        Expanded(
          child: AppTextField(
            textEditingController: controller.userMobileCtrl,
            titleText: AppStrings.mobile,
            keyboardType: TextInputType.phone,
          ),
        ),
      ],
    );
  }

  // 🔹 Table Info
  Widget _buildTableFields(order) {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            textEditingController: TextEditingController(
              text: order.tableId?.tableNumber ?? "T01",
            ),
            titleText: AppStrings.tableNumber,
            readOnly: true,
          ),
        ),
        horizontalSpace12,
        Expanded(
          child: AppTextField(
            textEditingController: TextEditingController(
              text: order.tableId?.tableNumber ?? "T01",
            ),
            titleText: AppStrings.tableNumber,
            readOnly: true,
          ),
        ),
      ],
    );
  }

  // 🔹 Item Header
  Widget _buildItemHeader() {
    return Container(
      color: Colors.grey.shade200,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: const Row(
        children: [
          Expanded(
              flex: 3,
              child: Text(AppStrings.name,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
              child: Text(AppStrings.variant,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 1,
              child: Text(AppStrings.qty,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 1,
              child: Text(AppStrings.price,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 1,
              child: Text(AppStrings.total,
                  style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  // 🔹 Items List
  Widget _buildItemList(order) {
    return ListView.builder(
      itemCount: order.items?.length ?? 0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final item = order.items![index];
        final qty = item.quantity ?? 1;
        final price = item.priceAtOrderTime ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: item.menuItemId?.name ?? '',
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: item.variantLabel ?? '',
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 1,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: qty.toString(),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 1,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: price.toString(),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 1,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: (qty * price).toString(),
                  ),
                  readOnly: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔹 Charges Section
  Widget _buildCharges(order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(AppStrings.chargesSummary),
        _chargeRow(AppStrings.subTotal, "₹${order.charges?.subTotal ?? 0}"),
        ...?order.charges?.taxes?.map(
          (t) => _chargeRow("${t.name} (${t.percentage}%)", "₹${t.amount}"),
        ),
        _chargeRow(
            AppStrings.serviceCharge, "₹${order.charges?.serviceCharge ?? 0}"),
        _chargeRow(
            AppStrings.tableCharge, "₹${order.charges?.tableCharge ?? 0}"),
        _chargeRow(AppStrings.discount, "-₹${order.charges?.discount ?? 0}"),
        const Divider(thickness: 1.2),
        _chargeRow(AppStrings.grandTotal, "₹${order.charges?.grandTotal ?? 0}",
            bold: true),
      ],
    );
  }

  // 🔹 Create Invoice Button
  // Widget _buildCreateInvoiceButton(order) {
  //   return SizedBox(
  //     width: double.infinity,
  //     height: 48,
  //     child: ElevatedButton.icon(
  //       style: ElevatedButton.styleFrom(
  //         backgroundColor: AppColors.primary,
  //         shape:
  //             RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //       ),
  //       onPressed: () => controller.handleCreateInvoice(order),
  //       icon: const Icon(Icons.receipt, color: AppColors.white),
  //       label: Obx(
  //         () => controller.loading.value
  //             ? const SizedBox(
  //                 height: 20,
  //                 width: 20,
  //                 child: CircularProgressIndicator(
  //                     strokeWidth: 2, color: AppColors.white),
  //               )
  //             : const Text(AppStrings.createInvoice, style: f16RegularWhite),
  //       ),
  //     ),
  //   );
  // }
// 🔹 Create Invoice Button
  Widget _buildCreateInvoiceButton(order) {
    return PrimaryButton(
      onPressed: () => {
        log("Create Invoice Button Pressed"),
        controller.handleCreateInvoice(order),
      },
      text: AppStrings.printInvoice,
    );
  }

  // 🔹 Helpers
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: f16BoldPrimary),
    );
  }

  Widget _chargeRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
