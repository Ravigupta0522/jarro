import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

import 'package:vfoods/features/admin/invoice/widgets/invoice_textfield.dart';

class CreateInvoiceScreen extends GetView<AdminInvoiceController> {
  CreateInvoiceScreen({super.key});
  final AuthController auth = Get.find<AuthController>();

  @override
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: const Color(0xFFFDFDFD), // Very light background
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopActions(),
                verticalSpace20,
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(30),
                  child: Obx(
                    () => AbsorbPointer(
                      absorbing: controller.loading.value,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          topHeader(auth),
                          verticalSpace20,

                          // Order & Invoice ID
                          Row(
                            children: [
                              Expanded(
                                child: InvoiceField(
                                  readOnly: true,
                                  title: "ORDER NO.",
                                  controller: TextEditingController(
                                      text: controller.order.orderNumber ?? ''),
                                ),
                              ),
                              horizontalSpace15,
                              Expanded(
                                child: InvoiceField(
                                  readOnly: true,
                                  title: "INVOICE ID",
                                  controller: TextEditingController(
                                      text:
                                          "INV-${controller.order.id?.substring(0, 5) ?? ''}"),
                                ),
                              ),
                            ],
                          ),
                          verticalSpace15,

                          // User Info
                          Row(
                            children: [
                              Expanded(
                                child: InvoiceField(
                                  readOnly: true,
                                  title: "NAME",
                                  controller: TextEditingController(
                                      text: controller.order.user?.name ??
                                          controller.userNameCtrl.text),
                                ),
                              ),
                              horizontalSpace15,
                              Expanded(
                                child: InvoiceField(
                                  readOnly: true,
                                  title: "MOBILE",
                                  controller: TextEditingController(
                                      text: controller.order.user?.mobile ??
                                          controller.userMobileCtrl.text),
                                ),
                              ),
                            ],
                          ),
                          verticalSpace15,

                          // Table Number
                          InvoiceField(
                            title: "TABLE NUMBER",
                            controller: TextEditingController(
                              text: controller.order.tableId?.tableNumber
                                      ?.capitalizeFirstLetter() ??
                                  "T01",
                            ),
                          ),
                          verticalSpace20,

                          // Items Table
                          _buildItemsTable(),
                          verticalSpace20,

                          // Charges
                          chargesSummary(),

                          verticalSpace20,

                          // Payment & Footer
                          paymentStatus(),
                          verticalSpace30,

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () => controller.handleCreateInvoice(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF0F5156), // Teal color
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 0,
                              ),
                              child: Obx(() => Text(
                                    controller.loading.value
                                        ? "Processing..."
                                        : "Print Invoice",
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  )),
                            ),
                          ),

                          verticalSpace20,
                          const Center(
                            child: Text(
                              "Thank you!",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54),
                            ),
                          ),
                          Center(
                              child: TextButton(
                            onPressed: () {},
                            child: const Text("Terms  Privacy",
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey)),
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, size: 18, color: Colors.brown),
          label: const Text("Back to Billing",
              style:
                  TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
        ),
        Row(
          children: [
            _actionButton("PDF", Icons.download_rounded),
            horizontalSpace10,
            _actionButton("Email", Icons.send_rounded),
          ],
        )
      ],
    );
  }

  Widget _actionButton(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EFEF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.black87),
          horizontalSpace5,
          Text(text,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  // 🔹 Header
  Widget topHeader(AuthController auth) {
    return Center(
      child: Column(
        children: [
          Text(auth.user.value!.username!.capitalizeFirstLetter(),
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87)),
          verticalSpace5,
          const Text("TAX INVOICE",
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB57070),
                  letterSpacing: 1)),
          verticalSpace5,
          Text(
            "Date: ${DateTime.now().toLocal().toString().split(' ')[0]}",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          verticalSpace20,
        ],
      ),
    );
  }

  Widget _buildItemsTable() {
    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9), // Light gray header
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(flex: 3, child: _tableHeader("NAME", TextAlign.left)),
              Expanded(flex: 2, child: _tableHeader("VARIANT", TextAlign.left)),
              Expanded(flex: 1, child: _tableHeader("QTY", TextAlign.center)),
              Expanded(flex: 2, child: _tableHeader("PRICE", TextAlign.right)),
              Expanded(flex: 2, child: _tableHeader("TOTAL", TextAlign.right)),
            ],
          ),
        ),
        verticalSpace10,
        // Items List
        Builder(builder: (context) {
          final items = controller.order.items;
          if (items == null || items.isEmpty) return const SizedBox();

          return ListView.separated(
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (c, i) =>
                const Divider(color: Colors.transparent, height: 16),
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        item.menuItemId?.name?.capitalizeFirstLetter() ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.variantLabel?.capitalizeFirstLetter() ?? '',
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        "${controller.itemQtyCtrls[index].text}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        controller.itemPriceCtrls[index].text,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        controller.itemTotalCtrls[index].text,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _tableHeader(String text, TextAlign align) {
    return Text(
      text,
      textAlign: align,
      style: const TextStyle(
        color: Color(0xFFB57070),
        fontWeight: FontWeight.bold,
        fontSize: 10,
        letterSpacing: 0.5,
      ),
    );
  }

  // 🔹 Charges Section
  Widget chargesSummary() {
    return Obx(() {
      final charges = controller.charges.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle("Charges Summary"),
          _chargeRow("Subtotal", charges.subTotal?.toString() ?? '0',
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

          verticalSpace20,

          // Grand Total Highlighted
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE5E5), // Pinkish background
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Grand Total",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87)),
                Text(
                  charges.grandTotal?.toStringAsFixed(2) ?? '0',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFFD32F2F)),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _chargeRow(String title, String value,
      {TextStyle? textStyle,
      bool readOnly = false,
      TextEditingController? controller,
      Function(String)? onChanged}) {
    final controllerField = controller ?? TextEditingController(text: value);
    // Use simple row for read-only values to look like text if readOnly is true and no controller passed?
    // Actually, originally used InvoiceField.
    // To match design: Subtotal  55 (Text)
    // But Service Charge etc are editable inputs in original code.
    // I will use InvoiceField for editable ones, and Text for readOnly ones to Match the clean design.

    if (readOnly && controller == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500)),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500)),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("PAYMENT METHOD",
            style: TextStyle(
                color: Color(0xFFB57070),
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 0.5)),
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

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
          style: const TextStyle(
              color: Color(0xFFD32F2F),
              fontWeight: FontWeight.bold,
              fontSize: 14)),
    );
  }
}
