import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class CreateInvoicePayment extends GetView<AdminInvoiceController> {
  const CreateInvoicePayment({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.payment_outlined,
                size: 18, color: AppColors.primary),
            horizontalSpace8,
            Text(AppStrings.paymentMethod.tr, style: f12BoldPrimary),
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
      _paymentItem(AppStrings.cash.tr, Icons.money, Colors.green),
      _paymentItem(AppStrings.card.tr, Icons.credit_card, Colors.blue),
      _paymentItem(AppStrings.upi.tr, Icons.qr_code_scanner, Colors.purple),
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
}
