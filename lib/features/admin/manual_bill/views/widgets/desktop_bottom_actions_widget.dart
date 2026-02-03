import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/compact_text_field.dart';

class DesktopBottomActionsWidget extends GetView<ManualBillController> {
  const DesktopBottomActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      double grandTotal = controller.grandTotal;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CompactTextField(
                    controller: controller.discountController,
                    labelText: AppStrings.discount,
                    keyboardType: TextInputType.number,
                  ),
                ),
                horizontalSpace6,

                // Discount Type Dropdown (₹/%)
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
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
                      }
                    },
                  ),
                ),
                horizontalSpace6,

                // Customer Mobile Field
                Expanded(
                  flex: 3,
                  child: CompactTextField(
                    controller: controller.userMobileController,
                    labelText: AppStrings.userMobileOptional,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    prefixText: AppStrings.prefixPlus91,
                  ),
                ),
              ],
            ),

            verticalSpace12,

            // Total and Proceed Button
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.total,
                      style: f14RegularGrey,
                    ),
                    Text(
                      "₹${grandTotal.toStringAsFixed(2)}",
                      style: f18BoldPrimary,
                    ),
                  ],
                ),
                horizontalSpace30,
                Expanded(
                  child: SizedBox(
                    height: 45,
                    child: PrimaryButton(
                      onPressed: controller.onProceedToBill,
                      text: AppStrings.proceedToBill,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
