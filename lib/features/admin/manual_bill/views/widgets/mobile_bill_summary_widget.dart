import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MobileBillSummaryWidget extends GetView<ManualBillController> {
  const MobileBillSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      double subtotal = controller.itemTotal;
      double discount = controller.calculatedDiscount;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        color: Colors.white,
        child: Column(
          children: [
            _row(AppStrings.subTotal, "₹${subtotal.toStringAsFixed(2)}"),
            if (discount > 0) ...[
              verticalSpace5,
              _row(AppStrings.discount, "- ₹${discount.toStringAsFixed(2)}",
                  valueColor: AppColors.green),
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
                  verticalSpace5,
                  _row(
                      charge.type == 'percentage'
                          ? "${charge.name} (${charge.value}${AppStrings.percentSymbol})"
                          : (charge.name ?? AppStrings.empty),
                      "₹${chargeAmount.toStringAsFixed(2)}"),
                ],
              );
            }),
            verticalSpace5,
            Divider(color: AppColors.grey.withOpacity(.3)),
            verticalSpace10,
          ],
        ),
      );
    });
  }

  Widget _row(
    String title,
    String value, {
    bool isBold = false,
    double fontSize = 14,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: isBold ? f16BoldBlack : f14RegularBlack,
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? AppColors.black,
          ),
        ),
      ],
    );
  }
}
