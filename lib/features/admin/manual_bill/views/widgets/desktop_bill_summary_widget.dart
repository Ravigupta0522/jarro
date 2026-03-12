import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class DesktopBillSummaryWidget extends GetView<ManualBillController> {
  const DesktopBillSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      double subtotal = controller.itemTotal;
      double discount = controller.calculatedDiscount;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.grey200, width: 1),
          ),
        ),
        child: Column(
          children: [
            _summaryRow("${AppStrings.subTotal.tr}:", subtotal.toStringAsFixed(2)),
            if (discount > 0) ...[
              verticalSpace2,
              _summaryRow("${AppStrings.discount.tr}:",
                  "- ₹${discount.toStringAsFixed(0)}"),
            ],
            ...controller.chargesList.map((charge) {
              if (charge.isActive != true) return const SizedBox.shrink();

              double chargeAmount = 0;
              if (charge.type == 'percentage') {
                chargeAmount = (subtotal * (charge.value ?? 0) / 100);
              } else {
                chargeAmount = (charge.value ?? 0).toDouble();
              }

              if (chargeAmount <= 0) return const SizedBox.shrink();

              return Column(
                children: [
                  verticalSpace2,
                  _summaryRow(
                      charge.type == 'percentage'
                          ? "${charge.name} (${charge.value}${AppStrings.percentSymbol.tr}):"
                          : "${charge.name}:",
                      "₹${chargeAmount.toStringAsFixed(2)}"),
                ],
              );
            }),
          ],
        ),
      );
    });
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: f14RegularBlack),
        Text(value, style: f14RegularBlack),
      ],
    );
  }
}
