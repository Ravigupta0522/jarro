import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class DesktopCartWidget extends GetView<ManualBillController> {
  const DesktopCartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Make cart panel width responsive
    final screenWidth = Get.width;
    final cartWidth =
        screenWidth > 1400 ? 380.0 : (screenWidth > 1200 ? 340.0 : 320.0);

    return Container(
      width: cartWidth,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          left: BorderSide(color: AppColors.grey200, width: 1),
        ),
      ),
      child: Obx(() {
        if (controller.cart.isEmpty) {
          return EmptyStateWidget(
            imagePath: Assets.icons.emptyState.path,
            title: AppStrings.yourCartEmpty,
            subtitle: AppStrings.yourCartEmptyMessage,
            imageWidth: 200,
            imageHeight: 200,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppStrings.yourCart,
                style: f16BoldPrimary,
              ),
            ),
            Expanded(child: _buildCartList()),
            _buildBillSummary(),
            _buildBottomActions(),
          ],
        );
      }),
    );
  }

  Widget _buildCartList() {
    return Obx(() {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.cart.length,
        separatorBuilder: (_, __) => const Divider(height: 24),
        itemBuilder: (_, index) {
          final item = controller.cart[index];
          final qty = item.quantity;
          final price = item.price.toInt();

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrls?.isNotEmpty == true
                      ? "${AppConstants.baseUrl}/${item.imageUrls!.first}"
                      : AppStrings.foodImageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.restaurant,
                          size: 24, color: Colors.grey),
                    );
                  },
                ),
              ),
              horizontalSpace10,

              // Item Details (Flexible)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name ?? "",
                      style: f14BoldBlack,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    verticalSpace4,

                    // Variant and Price Row
                    Row(
                      children: [
                        Text("x$qty", style: f12RegularGrey),
                        horizontalSpace8,
                        Text("₹$price", style: f12BoldPrimary),
                        horizontalSpace8,

                        // Variant Chip (if exists)
                        if (item.variant != null)
                          HoverWidget(
                            onTap: () => controller.onCartVariantChange(item),
                            builder: (isHovered) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isHovered
                                      ? AppColors.primary.withOpacity(0.2)
                                      : AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: isHovered
                                        ? AppColors.primary
                                        : AppColors.primary.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.variant!.label!
                                          .capitalizeFirstLetter(),
                                      style: f12RegularGrey.copyWith(
                                        color: AppColors.primary,
                                        fontSize: 9,
                                      ),
                                    ),
                                    horizontalSpace2,
                                    if ((controller.menuList
                                                .firstWhereOrNull(
                                                    (m) => m.id == item.id)
                                                ?.variants
                                                ?.length ??
                                            0) >
                                        1)
                                      const Icon(
                                        Icons.arrow_drop_down,
                                        size: 12,
                                        color: AppColors.primary,
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              horizontalSpace10,

              // Counter Button (Right Side)
              Column(
                children: [
                  SizedBox(
                    height: 32,
                    width: 85,
                    child: ItemCounterButton(
                      quantity: qty,
                      onIncrement: (newQty) {
                        controller.addItem(
                          MenuItem(
                            id: item.id,
                            name: item.name,
                            imageUrls: item.imageUrls,
                            variants:
                                item.variant != null ? [item.variant!] : null,
                          ),
                        );
                      },
                      onDecrement: (newQty) {
                        controller.decreaseItem(
                          MenuItem(
                            id: item.id,
                            name: item.name,
                            imageUrls: item.imageUrls,
                            variants:
                                item.variant != null ? [item.variant!] : null,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 📌 BILL SUMMARY SECTION
  // ---------------------------------------------------------------------------
  Widget _buildBillSummary() {
    return Obx(() {
      double subtotal = controller.itemTotal;
      double discount = controller.calculatedDiscount;

      // Calculate individual charges
      double cgst = 0;
      double sgst = 0;
      double serviceCharge = 0;

      for (var charge in controller.chargesList) {
        if (charge.isActive == true) {
          double chargeAmount = 0;
          if (charge.type == 'percentage') {
            chargeAmount = (subtotal * (charge.value ?? 0) / 100);
          } else {
            chargeAmount = (charge.value ?? 0).toDouble();
          }

          // Identify charge type by name
          final chargeName = charge.name?.toLowerCase() ?? '';
          if (chargeName.contains('cgst')) {
            cgst = chargeAmount;
          } else if (chargeName.contains('sgst')) {
            sgst = chargeAmount;
          } else if (chargeName.contains('service')) {
            serviceCharge = chargeAmount;
          }
        }
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.grey200, width: 1),
          ),
        ),
        child: Column(
          children: [
            _summaryRow("Sub Total:", subtotal.toStringAsFixed(2)),
            verticalSpace2,
            _summaryRow("Discount:", discount.toStringAsFixed(0)),
            verticalSpace2,
            _summaryRow("CGST (9%):", cgst.toStringAsFixed(2)),
            verticalSpace2,
            _summaryRow("SGST (9%):", sgst.toStringAsFixed(2)),
            verticalSpace2,
            _summaryRow("Service Charge:", serviceCharge.toStringAsFixed(2)),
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

  // ---------------------------------------------------------------------------
  // 📌 BOTTOM ACTIONS
  // ---------------------------------------------------------------------------
  Widget _buildBottomActions() {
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
                    labelText: "Discount",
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
                    labelText: "User Mobile (optional)",
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    prefixText: "+91 ",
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
                      "Total",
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
                      text: "Proceed to Bill",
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
