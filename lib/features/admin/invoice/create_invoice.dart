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
      body: ListView(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: _invoiceCard(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _invoiceCard() {
    return Obx(
      () => AbsorbPointer(
        absorbing: controller.loading.value,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tax Invoice',
                  style: f22SemiboldPrimary,
                ),
                _createInvoiceButtonTop(),
              ],
            ),
            verticalSpace20,
            _userInfoRow(),
            verticalSpace15,
            _orderAndTableRow(),
            verticalSpace20,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _itemsSection(),
                ),
                horizontalSpace20,
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _chargesSection(),
                      verticalSpace20,
                      _paymentSection(),
                    ],
                  ),
                ),
              ],
            ),
          ],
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

  Widget _orderAndTableRow() {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            readOnly: true,
            titleText: AppStrings.orderNo,
            textEditingController: TextEditingController(
              text: controller.order?.orderNumber ?? '',
            ),
            isRequired: false,
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: AppTextField(
            readOnly: true,
            titleText: AppStrings.invoiceId,
            textEditingController: TextEditingController(
              text: "INV-${controller.order?.id?.substring(0, 5) ?? ''}",
            ),
            isRequired: false,
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: AppTextField(
            titleText: AppStrings.tableNumber,
            textEditingController: controller.tableNumberCtrl,
            hintText: 'Enter table number',
            isRequired: false,
          ),
        ),
      ],
    );
  }

  Widget _userInfoRow() {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            titleText: AppStrings.name,
            textEditingController: controller.userNameCtrl,
            hintText: 'Enter customer name',
            isRequired: false,
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: AppTextField(
            titleText: AppStrings.mobile,
            textEditingController: controller.userMobileCtrl,
            hintText: 'Enter mobile number',
            keyboardType: TextInputType.phone,
            isRequired: false,
          ),
        ),
      ],
    );
  }

  Widget _userInfoAndTableRow() {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            titleText: AppStrings.name,
            textEditingController: controller.userNameCtrl,
            hintText: 'Enter customer name',
            isRequired: false,
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: AppTextField(
            titleText: AppStrings.mobile,
            textEditingController: controller.userMobileCtrl,
            hintText: 'Enter mobile number',
            keyboardType: TextInputType.phone,
            isRequired: false,
          ),
        ),
        horizontalSpace15,
        Expanded(
          child: AppTextField(
            titleText: AppStrings.tableNumber,
            textEditingController: controller.tableNumberCtrl,
            hintText: 'Enter table number',
            isRequired: false,
          ),
        ),
      ],
    );
  }

  Widget _tableNumberField() {
    return AppTextField(
      titleText: AppStrings.tableNumber,
      textEditingController: controller.tableNumberCtrl,
      hintText: 'Enter table number (e.g., T01)',
      isRequired: false,
    );
  }

  Widget _itemsSection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _itemsHeader(),
          _itemsList(),
        ],
      ),
    );
  }

  Widget _itemsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text('Menu Items', style: f14BoldBlack),
          ),
          Expanded(
            flex: 2,
            child: Text('Variants', style: f14BoldBlack),
          ),
          Expanded(
            flex: 1,
            child:
                Text('Qty', style: f14BoldBlack, textAlign: TextAlign.center),
          ),
          Expanded(
            flex: 2,
            child:
                Text('Price', style: f14BoldBlack, textAlign: TextAlign.right),
          ),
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
          Divider(color: Colors.grey.shade200, height: 1),
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  item.menuItemId?.name?.capitalizeFirstLetter() ??
                      item.name?.capitalizeFirstLetter() ??
                      '',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  item.variantLabel?.capitalizeFirstLetter() ?? '',
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  controller.itemQtyCtrls[index].text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  controller.itemPriceCtrls[index].text,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 14),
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

      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: const BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: const Text('Charges Summary', style: f14BoldBlack),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _chargeRow(
                      AppStrings.subtotal, _calculateSubtotal().toString(),
                      readOnly: true),
                  verticalSpace5,
                  if (charges != null && charges.isNotEmpty)
                    ...charges.where((charge) => charge.isActive == true).map(
                      (charge) {
                        final displayValue = charge.type == 'percentage'
                            ? '${charge.value}%'
                            : '₹${charge.value}';
                        final calculatedAmount = _calculateChargeAmount(charge);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: _chargeRow(
                            '${charge.name} ($displayValue)',
                            calculatedAmount.toStringAsFixed(2),
                            readOnly: true,
                          ),
                        );
                      },
                    ),
                  if (tableCharge > 0) ...[
                    _chargeRow(
                      'Table Charge',
                      tableCharge.toStringAsFixed(2),
                      readOnly: true,
                    ),
                    verticalSpace5,
                  ],
                  _discountField(),
                  verticalSpace10,
                  _grandTotal(_calculateGrandTotal()),
                ],
              ),
            ),
          ],
        ),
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

    // Calculate and subtract discount (support both amount and percentage)
    final discountValue = double.tryParse(controller.discountCtrl.text) ?? 0;
    double discount = 0;

    if (controller.discountType.value == 'percentage') {
      // Calculate percentage of subtotal + charges
      discount = (total * discountValue / 100);
    } else {
      // Direct amount
      discount = discountValue;
    }

    total -= discount;

    return total;
  }

  Widget _discountField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(AppStrings.discount, style: f14BoldBlack),
          Obx(() => Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: TextField(
                      controller: controller.discountCtrl,
                      keyboardType: TextInputType.number,
                      style: f12RegularBlack,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      onChanged: (_) => controller.updateCharges(),
                      decoration: InputDecoration(
                        labelText: "",
                        labelStyle: f12RegularGrey,
                        counterText: "",
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  horizontalSpace8,
                  // Discount Type Dropdown (₹/%)
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.white,
                    ),
                    child: DropdownButton<String>(
                      value: controller.discountType.value,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.arrow_drop_down, size: 18),
                      items: [
                        DropdownMenuItem(
                          value: 'amount',
                          child: Icon(
                            Icons.currency_rupee,
                            size: 18,
                            color: controller.discountType.value == 'amount'
                                ? AppColors.primary
                                : Colors.grey,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'percentage',
                          child: Icon(
                            Icons.percent,
                            size: 18,
                            color: controller.discountType.value == 'percentage'
                                ? AppColors.primary
                                : Colors.grey,
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          controller.discountType.value = value;
                          controller.updateCharges();
                        }
                      },
                    ),
                  ),
                ],
              )),
        ],
      ),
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

    // Special styling for discount field (like in the image)
    if (title.toLowerCase().contains('discount')) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: f14BoldBlack),
            Container(
              width: 150,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text(
                    '₹',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  horizontalSpace8,
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      textAlign: TextAlign.right,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: '0',
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      onChanged: onChanged,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.grey,
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Default styling for other editable fields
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
    return IconButton(
      onPressed: () {
        // Preview or print functionality
      },
      icon: const Icon(Icons.print_outlined),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.grey100,
        foregroundColor: AppColors.primary,
      ),
      tooltip: 'Print Preview',
    );
  }

  Widget _createInvoiceButtonTop() {
    return Obx(
      () => ElevatedButton.icon(
        onPressed: controller.loading.value
            ? null
            : () => controller.handleCreateInvoice(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
        ),
        icon: controller.loading.value
            ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.receipt_long_rounded, size: 18),
        label: Text(
          controller.loading.value ? 'Creating...' : AppStrings.createInvoice,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _createInvoiceButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: controller.loading.value
              ? null
              : () => controller.handleCreateInvoice(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          child: controller.loading.value
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long_rounded, size: 20),
                    SizedBox(width: 10),
                    Text(
                      AppStrings.createInvoice,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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
