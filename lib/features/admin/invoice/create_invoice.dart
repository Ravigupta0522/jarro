import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/invoice_controller.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final controller = Get.find<InvoiceController>();
  final adminOrderCtrl = Get.find<AdminOrderController>();

  @override
  void initState() {
    super.initState();
    final order = adminOrderCtrl.selectedOrder.value;
    if (order != null) {
      controller.initControllers(order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = adminOrderCtrl.selectedOrder.value;
    return AppScaffold(
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth > 900;
                    return Center(
                      child: SizedBox(
                        width: isDesktop ? 600 : double.infinity,
                        child: Card(
                          elevation: 2,
                          shape: const RoundedRectangleBorder(
                            side: BorderSide(
                              color: Colors.black54,
                              width: 0.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Obx(() => AbsorbPointer(
                                  absorbing: controller.loading.value,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildHeader(),
                                      _buildOrderInfo(order),
                                      verticalSpace12,
                                      _buildUserFields(),
                                      verticalSpace10,
                                      _buildTableFields(order),
                                      verticalSpace12,
                                      _buildItemHeader(),
                                      _buildItemList(order),
                                      verticalSpace20,
                                      _buildCharges(order),
                                      Divider(
                                        thickness: 1.2,
                                        color: Colors.grey.shade300,
                                      ),
                                      verticalSpace30,
                                      Align(
                                        alignment: Alignment.center,
                                        child: _buildCreateInvoiceButton(order),
                                      ),
                                    ],
                                  ),
                                )),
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

  // 🔹 Header Section
  Widget _buildHeader() {
    return Column(
      children: [
        Center(
          child: Column(
            children: [
              const Text(AppStrings.restaurantName, style: f20BoldBlack),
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
        horizontalSpace12,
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
              horizontalSpace5,
              Expanded(
                flex: 2,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: item.variantLabel ?? '',
                  ),
                ),
              ),
              horizontalSpace5,
              Expanded(
                flex: 1,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: qty.toString(),
                  ),
                ),
              ),
              horizontalSpace5,
              Expanded(
                flex: 1,
                child: AppTextField(
                  textEditingController: TextEditingController(
                    text: price.toString(),
                  ),
                  contentPadding: EdgeInsets.zero,
                  scrollPadding: EdgeInsets.zero,
                ),
              ),
              horizontalSpace5,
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
  Widget _buildCreateInvoiceButton(order) {
    return Obx(() => PrimaryButton(
          onPressed: () {
            log("Create Invoice Button Pressed");
            controller.handleCreateInvoice(order);
          },
          text: controller.loading.value
              ? "Processing..."
              : AppStrings.printInvoice,
        ));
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
