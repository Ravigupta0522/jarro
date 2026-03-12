import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class InvoicePaymentSelection extends GetView<AdminInvoiceController> {
  const InvoicePaymentSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _paymentOptionButton(AppStrings.upi.tr, Icons.qr_code)),
        horizontalSpace10,
        Expanded(child: _paymentOptionButton(AppStrings.cash.tr, Icons.money)),
        horizontalSpace10,
        Expanded(
            child: _paymentOptionButton(AppStrings.card.tr, Icons.credit_card)),
      ],
    );
  }

  Widget _paymentOptionButton(String label, IconData icon) {
    return Obx(() {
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
                  style: isSelected ? f12BoldWhite : f12BoldGrey600,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
