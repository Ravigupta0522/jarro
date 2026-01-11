import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_textfield.dart';

class CreateInvoiceScreen extends GetView<AdminInvoiceController> {
  CreateInvoiceScreen({super.key});

  final AuthController auth = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: _invoiceCard(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _invoiceCard() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: _cardDecoration(),
      child: Obx(
        () => AbsorbPointer(
          absorbing: controller.loading.value,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerSection(),
                  verticalSpace20,
                  _orderInvoiceRow(),
                  verticalSpace15,
                  _userInfoRow(),
                  verticalSpace15,
                  _tableNumberField(),
                  verticalSpace20,
                  _itemsSection(),
                  verticalSpace20,
                  _chargesSection(),
                  verticalSpace20,
                  _paymentSection(),
                  verticalSpace20,
                  _footerSection(),
                ],
              ),
              Positioned(
                right: 0,
                top: 0,
                child: _printButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerSection() {
    return Center(
      child: Column(
        children: [
          Text(
            auth.user.value!.username!.capitalizeFirstLetter(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          // Restaurant Address
          if (auth.restaurant.value?.address != null) ...[
            Text(
              auth.restaurant.value!.address!,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          verticalSpace5,
          const Text(AppStrings.taxInvoice, style: f16BoldPrimary),
          Text(
            "Date: ${DateTime.now().toLocal().toString().split(' ')[0]}",
            style: f12BoldGrey,
          ),
        ],
      ),
    );
  }

  Widget _orderInvoiceRow() {
    return Row(
      children: [
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.orderNo,
            controller: TextEditingController(
              text: controller.order?.orderNumber ?? '',
            ),
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.invoiceNumber,
            controller: TextEditingController(
              text: "INV-${controller.order?.id?.substring(0, 5) ?? ''}",
            ),
          ),
        ),
      ],
    );
  }

  Widget _userInfoRow() {
    return Row(
      children: [
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.name,
            controller: TextEditingController(
              text:
                  controller.order?.user?.name ?? controller.userNameCtrl.text,
            ),
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: InvoiceField(
            readOnly: true,
            title: AppStrings.mobile,
            controller: TextEditingController(
              text: controller.order?.user?.mobile ??
                  controller.userMobileCtrl.text,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tableNumberField() {
    return InvoiceField(
      title: AppStrings.tableNumber,
      controller: TextEditingController(
        text: controller.order?.tableId?.tableNumber?.capitalizeFirstLetter() ??
            "T01",
      ),
    );
  }

  Widget _itemsSection() {
    return Column(
      children: [
        _itemsHeader(),
        verticalSpace10,
        _itemsList(),
      ],
    );
  }

  Widget _itemsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
              flex: 3, child: _tableHeader(AppStrings.name, TextAlign.left)),
          Expanded(
              flex: 2,
              child: _tableHeader(AppStrings.variants, TextAlign.left)),
          Expanded(
              flex: 1, child: _tableHeader(AppStrings.qty, TextAlign.center)),
          Expanded(
              flex: 2, child: _tableHeader(AppStrings.price, TextAlign.right)),
          Expanded(
              flex: 2, child: _tableHeader(AppStrings.total, TextAlign.right)),
        ],
      ),
    );
  }

  Widget _itemsList() {
    final items = controller.order?.items;
    if (items == null || items.isEmpty) return const SizedBox();

    return ListView.separated(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) =>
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
                  item.menuItemId?.name?.capitalizeFirstLetter() ??
                      item.name?.capitalizeFirstLetter() ??
                      '',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  item.variantLabel?.capitalizeFirstLetter() ?? '',
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  controller.itemQtyCtrls[index].text,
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
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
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
  }

  Widget _tableHeader(String text, TextAlign align) {
    return Text(text, textAlign: align, style: f14BoldPrimary);
  }

  // =========================
  // CHARGES SECTION
  // =========================
  Widget _chargesSection() {
    return Obx(() {
      controller.refreshTrigger.value;

      final paymentSettings = auth.paymentSettings.value;
      final charges = paymentSettings?.charges;
      final tableCharge =
          double.tryParse(controller.tableChargeCtrl.text) ?? 0.0;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(AppStrings.chargesSummary),
          _chargeRow(AppStrings.subtotal, _calculateSubtotal().toString(),
              readOnly: true),
          verticalSpace10,
          if (charges != null && charges.isNotEmpty)
            ...charges.where((charge) => charge.isActive == true).map(
              (charge) {
                final displayValue = charge.type == 'percentage'
                    ? '${charge.value}%'
                    : '₹${charge.value}';
                final calculatedAmount = _calculateChargeAmount(charge);

                return _chargeRow(
                  '${charge.name} ($displayValue)',
                  calculatedAmount.toStringAsFixed(2),
                  readOnly: true,
                );
              },
            ),
          if (tableCharge > 0) ...[
            _chargeRow(
              'Table Charge',
              tableCharge.toStringAsFixed(2),
              readOnly: true,
            ),
          ],
          verticalSpace10,
          _editableCharge(AppStrings.discount, controller.discountCtrl),
          verticalSpace20,
          _grandTotal(_calculateGrandTotal()),
        ],
      );
    });
  }

  double _calculateSubtotal() {
    double total = 0;
    for (var ctrl in controller.itemTotalCtrls) {
      total += double.tryParse(ctrl.text) ?? 0;
    }
    return total;
  }

  double _calculateChargeAmount(charge) {
    final subtotal = _calculateSubtotal();
    if (charge.type == 'percentage') {
      return subtotal * (charge.value ?? 0) / 100;
    } else {
      return (charge.value ?? 0).toDouble();
    }
  }

  double _calculateGrandTotal() {
    final paymentSettings = auth.paymentSettings.value;
    final charges = paymentSettings?.charges;
    double total = _calculateSubtotal();

    // Add all active charges
    if (charges != null) {
      for (var charge in charges.where((c) => c.isActive == true)) {
        total += _calculateChargeAmount(charge);
      }
    }

    // Add table charge
    final tableCharge = double.tryParse(controller.tableChargeCtrl.text) ?? 0;
    total += tableCharge;

    // Subtract discount
    final discount = double.tryParse(controller.discountCtrl.text) ?? 0;
    total -= discount;

    return total;
  }

  Widget _editableCharge(String title, TextEditingController controllerField) {
    return _chargeRow(
      title,
      controllerField.text,
      controller: controllerField,
      onChanged: (_) => controller.updateCharges(),
    );
  }

  Widget _grandTotal(double? total) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(AppStrings.grandTotal, style: f16BoldPrimary),
          Text(
            total?.toStringAsFixed(2) ?? '0',
            style: f16BoldPrimary,
          ),
        ],
      ),
    );
  }

  Widget _chargeRow(
    String title,
    String value, {
    bool readOnly = false,
    TextEditingController? controller,
    Function(String)? onChanged,
  }) {
    final ctrl = controller ?? TextEditingController(text: value);

    if (readOnly && controller == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: f14BoldBlack),
            Text(value, style: f14BoldBlack),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: f14BoldBlack),
          SizedBox(
            width: 100,
            child: InvoiceField(
              controller: ctrl,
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

  Widget _paymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.payment_outlined,
                size: 18, color: AppColors.primary),
            horizontalSpace8,
            const Text(AppStrings.paymentMethod, style: f12BoldPrimary),
          ],
        ),
        verticalSpace5,
        Obx(() => _paymentDropdown()),
      ],
    );
  }

  Widget _paymentDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.textBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButton<String>(
        value: controller.selectedPaymentMethod.value,
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
        items: _paymentItems(),
        onChanged: (val) {
          if (val != null) controller.selectedPaymentMethod(val);
        },
      ),
    );
  }

  List<DropdownMenuItem<String>> _paymentItems() {
    return [
      _paymentItem(AppStrings.cash, Icons.money, Colors.green),
      _paymentItem(AppStrings.card, Icons.credit_card, Colors.blue),
      _paymentItem(AppStrings.upi, Icons.qr_code_scanner, Colors.purple),
    ];
  }

  DropdownMenuItem<String> _paymentItem(
      String value, IconData icon, Color color) {
    return DropdownMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          horizontalSpace10,
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _printButton() {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.3),
      child: InkWell(
        onTap: () => controller.handleCreateInvoice(),
        borderRadius: BorderRadius.circular(20),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                AppStrings.createInvoice,
                style: f14BoldWhite,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footerSection() {
    return Column(
      children: [
        Center(
          child: Text(
            AppStrings.thankYouForYourOrder,
            style: f12BoldPrimary.copyWith(color: Colors.black54),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () {},
            child: Text(
              AppStrings.poweredByJarro,
              style: f12BoldPrimary.copyWith(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withOpacity(0.05),
          blurRadius: 20,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: f14BoldPrimary),
    );
  }
}
