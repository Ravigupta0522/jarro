import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class ManualOrderPreviewDialog extends GetView<ManualBillController> {
  const ManualOrderPreviewDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Collect Payment & Generate Invoice",
                    style: f20BoldBlack,
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ),
                ],
              ),
              verticalSpace20,

              // 1. Items Net Total
              _buildSummaryRow(
                "Items Net Total",
                "₹${controller.itemTotal.toStringAsFixed(2)}",
                isBold: true,
              ),
              verticalSpace10,

              // 2. Dynamic Charges List
              Obx(
                () => Column(
                  children: controller.chargesList.map(
                    (charge) {
                      double amount = 0;
                      if (charge.type == 'percentage') {
                        amount =
                            (controller.itemTotal * (charge.value ?? 0) / 100);
                      } else {
                        amount = (charge.value ?? 0).toDouble();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Checkbox(
                                    value: charge.isActive ?? false,
                                    onChanged: (val) {
                                      charge.isActive = val;
                                      controller.chargesList.refresh();
                                    },
                                    activeColor: AppColors.primary,
                                  ),
                                ),
                                horizontalSpace10,
                                Text(
                                  "${charge.name ?? 'Charge'} ${charge.type == 'percentage' ? '(${charge.value}%)' : ''}",
                                  style: f16RegularGrey.copyWith(
                                      color: Colors.black87),
                                ),
                              ],
                            ),
                            Text(
                              "+₹${amount.toStringAsFixed(2)}",
                              style: f16RegularGrey.copyWith(
                                  color: Colors.black87),
                            ),
                          ],
                        ),
                      );
                    },
                  ).toList(),
                ),
              ),

              verticalSpace10,

              // 3. Discount Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Discount", style: f16BoldBlack),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Obx(() => Row(
                          children: [
                            _buildDiscountTypeBtn(
                              "₹ Amount",
                              controller.discountType.value == 'amount',
                              () => controller.discountType.value = 'amount',
                            ),
                            _buildDiscountTypeBtn(
                              "% Percent",
                              controller.discountType.value == 'percentage',
                              () =>
                                  controller.discountType.value = 'percentage',
                            ),
                          ],
                        )),
                  ),
                ],
              ),
              verticalSpace10,
              TextField(
                controller: controller.discountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter amount",
                  prefixIcon: const Icon(Icons.currency_rupee, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
              verticalSpace10,

              // Discount Applied
              Obx(() => _buildSummaryRow(
                    "Discount applied",
                    "- ₹${controller.calculatedDiscount.toStringAsFixed(2)}",
                    isBold: false,
                  )),
              const Divider(height: 30),

              // 4. Payable Total
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Payable total", style: f20BoldBlack),
                      Text(
                        "₹${controller.grandTotal.toStringAsFixed(2)}",
                        style: f20BoldBlack.copyWith(
                            fontSize: 24, color: AppColors.primary),
                      ),
                    ],
                  )),
              verticalSpace20,

              // 5. Payment Method
              Row(
                children: [
                  Expanded(
                    child: _buildPaymentMethodCard(
                      icon: Icons.money,
                      label: "Cash",
                      value: "Cash",
                    ),
                  ),
                  horizontalSpace10,
                  Expanded(
                    child: _buildPaymentMethodCard(
                      icon: Icons.qr_code,
                      label: "Online",
                      value: "Online",
                    ),
                  ),
                ],
              ),
              verticalSpace20,

              // 6. Action Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: Obx(() => ElevatedButton(
                      onPressed: controller.loading.value
                          ? null
                          : () {
                              Get.back();
                              controller.createManualBilling();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: controller.loading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Collect Payment & Generate Invoice",
                              style: f16BoldWhite,
                            ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold
              ? f16BoldBlack
              : f16RegularGrey.copyWith(color: Colors.black87),
        ),
        Text(
          value,
          style: isBold
              ? f16BoldBlack
              : f16RegularGrey.copyWith(color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildDiscountTypeBtn(
      String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Obx(() {
      final isSelected = controller.paymentMethod.value == value;
      return GestureDetector(
        onTap: () => controller.paymentMethod.value = value,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : Colors.grey,
              ),
              verticalSpace5,
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
