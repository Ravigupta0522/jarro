import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MobileBottomActionsWidget extends GetView<ManualBillController> {
  const MobileBottomActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      double grandTotal = controller.grandTotal;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Colors.white,
        child: Column(
          children: [
            // Discount & Mobile Fields
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: CompactTextField(
                    controller: controller.discountController,
                    labelText: AppStrings.discount.tr,
                    keyboardType: TextInputType.number,
                  ),
                ),
                horizontalSpace6,

                // Discount Type Dropdown (₹/%)
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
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
              ],
            ),
            verticalSpace5,
            CompactTextField(
              controller: controller.userMobileController,
              labelText: AppStrings.userMobileOptional.tr,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              prefixText: AppStrings.prefixPlus91.tr,
            ),
            verticalSpace10,

            // Total and Proceed Button
            Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 10, right: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.totalPayable.tr,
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
                        text: AppStrings.proceedToBill.tr,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
