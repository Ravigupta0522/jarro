import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/create_invoice_button.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_textfield.dart';

class CreateInvoiceCharges extends GetView<AdminInvoiceController> {
  const CreateInvoiceCharges({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Get.find<AuthController>();

    return Obx(() {
      controller.refreshTrigger.value;

      final paymentSettings = auth.paymentSettings.value;
      final charges = paymentSettings?.charges;
      final tableCharge =
          double.tryParse(controller.tableChargeCtrl.text) ?? 0.0;

      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.grey200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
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
                  _chargeRow(AppStrings.subtotal,
                      controller.subTotal.toStringAsFixed(2),
                      readOnly: true),
                  verticalSpace10,
                  if (charges != null && charges.isNotEmpty)
                    ...charges.where((charge) => charge.isActive == true).map(
                      (charge) {
                        final displayValue = charge.type == 'percentage'
                            ? '${charge.value}%'
                            : '₹${charge.value}';
                        final calculatedAmount =
                            controller.calculateChargeAmount(charge);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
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
                    verticalSpace4,
                  ],
                  _discountField(),
                  verticalSpace15,
                  _grandTotal(controller.grandTotal),
                  verticalSpace15,
                  Obx(() => _paymentButtons()),
                  verticalSpace20,
                  const SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: CreateInvoiceButton()),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _discountField() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(AppStrings.discount, style: f14BoldBlack),
        Obx(() => Row(
              children: [
                SizedBox(
                  width: 100,
                  height: 30, // Height fixed to 40
                  child: TextField(
                    controller: controller.discountCtrl,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    style: f14RegularBlack,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    onChanged: (_) => controller.updateCharges(),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.only(
                          left: 10, right: 10, bottom: 12),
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
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
                horizontalSpace8,
                // Discount Type Dropdown (₹/%)
                Container(
                  height: 30, // Height fixed to 40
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
    );
  }

  Widget _grandTotal(double? total) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(AppStrings.grandTotal, style: f16BoldPrimary),
        Text(
          total?.toStringAsFixed(2) ?? '0',
          style: f16BoldPrimary,
        ),
      ],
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
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: f14BoldBlack),
          Text(value, style: f14BoldBlack),
        ],
      );
    }

    // Special styling for discount field (like in the image)
    if (title.toLowerCase().contains('discount')) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: f14BoldBlack),
          Container(
            width: 150,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.grey200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Text(
                  '₹',
                  style: f14BoldGrey,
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
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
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

  Widget _paymentButtons() {
    return Row(
      children: [
        Expanded(child: _paymentOptionButton(AppStrings.upi, Icons.qr_code)),
        horizontalSpace10,
        Expanded(child: _paymentOptionButton(AppStrings.cash, Icons.money)),
        horizontalSpace10,
        Expanded(
            child: _paymentOptionButton(AppStrings.card, Icons.credit_card)),
      ],
    );
  }

  Widget _paymentOptionButton(String label, IconData icon) {
    bool isSelected = controller.selectedPaymentMethod.value == label;
    return SizedBox(
      child: InkWell(
        onTap: () => controller.selectedPaymentMethod(label),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
              verticalSpace4,
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
