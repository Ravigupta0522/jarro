import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

import 'package:vfoods/features/admin/invoice/widgets/invoice_textfield.dart';

class CreateInvoiceScreen extends GetView<AdminInvoiceController> {
  CreateInvoiceScreen({super.key});
  final AuthController auth = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth > 900;
                    return Center(
                      child: SizedBox(
                        width: isDesktop ? 750 : double.infinity,
                        child: Card(
                          elevation: 2,
                          shape: const RoundedRectangleBorder(
                            side: BorderSide(color: Colors.black54, width: 0.5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 10),
                            child: Obx(
                              () => AbsorbPointer(
                                absorbing: controller.loading.value,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    topHeader(auth),
                                    verticalSpace8,
                                    orderInfoTextfield(),
                                    verticalSpace8,
                                    userInfoTextfield(),
                                    verticalSpace10,
                                    tableFields(),
                                    verticalSpace8,
                                    menuItemHeader(),
                                    menuItemList(),
                                    verticalSpace10,
                                    chargesSummary(),
                                    const Divider(thickness: 1.2),
                                    verticalSpace10,
                                    paymentStatus(),
                                    verticalSpace30,
                                    Align(
                                      alignment: Alignment.center,
                                      child: createInvoiceButton(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Header
  Widget topHeader(AuthController auth) {
    return Column(
      children: [
        Center(
          child: Column(
            children: [
              Text(auth.user.value!.username!.capitalizeFirstLetter(),
                  style: f20BoldBlack),
              verticalSpace5,
              const Text(AppStrings.taxInvoice, style: f16BoldGrey),
            ],
          ),
        ),
        Text(
            "${AppStrings.date}: ${DateTime.now().toLocal().toString().split(' ')[0]}"),
        const Divider(thickness: 1.2),
      ],
    );
  }

  // 🔹 Order Info
  Widget orderInfoTextfield() {
    final order = controller.order;
    return Row(
      children: [
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.orderNo,
            controller: TextEditingController(text: order.orderNumber ?? ''),
          ),
        ),
        horizontalSpace12,
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.invoiceId,
            controller: TextEditingController(
                text: "INV-${order.id?.substring(0, 5) ?? ''}"),
          ),
        ),
      ],
    );
  }

  // 🔹 User Fields
  Widget userInfoTextfield() {
    final order = controller.order;
    return Row(
      children: [
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.customerName,
            controller: TextEditingController(
                text: order.user?.name ?? controller.userNameCtrl.text),
          ),
        ),
        horizontalSpace12,
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.mobile,
            controller: TextEditingController(
                text: order.user?.mobile ?? controller.userMobileCtrl.text),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }

  // 🔹 Table Fields
  Widget tableFields() {
    final order = controller.order;
    return Row(
      children: [
        Expanded(
          child: InvoiceField(
            title: AppStrings.tableNumber,
            controller: TextEditingController(
              text:
                  order.tableId?.tableNumber?.capitalizeFirstLetter() ?? "T01",
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }

  // 🔹 Item Header
  Widget menuItemHeader() {
    return Container(
      color: AppColors.grey200,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: const Row(
        children: [
          Expanded(
              flex: 3,
              child: Text(AppStrings.name,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 3,
              child: Text(AppStrings.variant,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 1,
              child: Text(AppStrings.qty,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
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

  Widget menuItemList() {
    final order = controller.order;
    if (order.items == null || order.items!.isEmpty) return const SizedBox();
    return ListView.builder(
      itemCount: order.items!.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final item = order.items![index];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: InvoiceField(
                  readOnly: true,
                  controller: TextEditingController(
                      text:
                          item.menuItemId?.name?.capitalizeFirstLetter() ?? ''),
                ),
              ),
              horizontalSpace5,
              Expanded(
                flex: Helpers.isDesktop ? 2 : 1,
                child: InvoiceField(
                  readOnly: true,
                  controller: TextEditingController(
                      text: item.variantLabel?.capitalizeFirstLetter() ?? ''),
                ),
              ),
              horizontalSpace5,
              Expanded(
                flex: Helpers.isDesktop ? 2 : 1,
                child: InvoiceField(
                  controller: controller.itemQtyCtrls[index],
                  textAlign: TextAlign.center,
                  onChanged: (_) => controller.updateItemTotal(index),
                ),
              ),
              horizontalSpace5,
              Expanded(
                flex: Helpers.isDesktop ? 2 : 1,
                child: InvoiceField(
                  controller: controller.itemPriceCtrls[index],
                  textAlign: TextAlign.right,
                  readOnly: true,
                ),
              ),
              horizontalSpace5,
              Expanded(
                flex: Helpers.isDesktop ? 2 : 1,
                child: InvoiceField(
                  controller: controller.itemTotalCtrls[index],
                  textAlign: TextAlign.right,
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
  Widget chargesSummary() {
    return Obx(() {
      final charges = controller.charges.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(AppStrings.chargesSummary),
          _chargeRow(AppStrings.subTotal, charges.subTotal?.toString() ?? '0',
              readOnly: true),
          if (charges.taxes != null)
            ...charges.taxes!.map((tax) => _chargeRow(
                "${tax.name} (${tax.percentage}%)",
                tax.amount?.toString() ?? '0',
                readOnly: true)),
          _chargeRow(
            AppStrings.serviceCharge,
            controller.serviceChargeCtrl.text,
            controller: controller.serviceChargeCtrl,
            onChanged: (_) => controller.updateCharges(),
          ),
          _chargeRow(
            AppStrings.tableCharge,
            controller.tableChargeCtrl.text,
            controller: controller.tableChargeCtrl,
            onChanged: (_) => controller.updateCharges(),
          ),
          _chargeRow(
            AppStrings.discount,
            controller.discountCtrl.text,
            controller: controller.discountCtrl,
            onChanged: (_) => controller.updateCharges(),
          ),
          const Divider(thickness: 1.2),
          _chargeRow(
              AppStrings.grandTotal,
              textStyle: f14BoldBlack,
              charges.grandTotal?.toString() ?? '0',
              readOnly: true),
        ],
      );
    });
  }

  Widget _chargeRow(String title, String value,
      {TextStyle? textStyle = f14BoldGrey,
      bool readOnly = false,
      TextEditingController? controller,
      Function(String)? onChanged}) {
    final controllerField = controller ?? TextEditingController(text: value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: textStyle),
          SizedBox(
            width: 100,
            child: InvoiceField(
              controller: controllerField,
              readOnly: readOnly,
              textAlign: TextAlign.right,
              title: null,
              onChanged: onChanged,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
        ],
      ),
    );
  }

// 🔹 Payment Status Dropdown using AppDropdown
  Widget paymentStatus() {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Payment Method",
            style: f14BoldBlack.copyWith(color: AppColors.black60)),
        verticalSpace5,
        Obx(
          () => AppDropdown<String>(
            items: const ['Cash', 'Card', 'UPI'],
            selectedItem: controller.selectedPaymentMethod.value,
            itemAsString: (item) => item,
            onChanged: (val) {
              controller.selectedPaymentMethod(val);
            },
            fillColor: AppColors.textBackgroundColor,
            enableSearch: false,
          ),
        ),
      ],
    );
  }

  Widget createInvoiceButton() {
    return Obx(() => PrimaryButton(
          onPressed: () {
            controller.handleCreateInvoice();
          },
          text: controller.loading.value
              ? "Processing..."
              : AppStrings.printInvoice,
        ));
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: f16BoldPrimary),
    );
  }
}
