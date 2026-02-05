import 'package:flutter/services.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class InvoiceDiscountSection extends GetView<AdminInvoiceController> {
  const InvoiceDiscountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(AppStrings.discount, style: f14BoldBlack),
        Obx(() => Row(
              children: [
                SizedBox(
                  width: 100,
                  height: 30,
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
                  height: 30,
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
}
