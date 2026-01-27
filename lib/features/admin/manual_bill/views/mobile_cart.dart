import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MobileCartScreen extends GetView<ManualBillController> {
  const MobileCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (controller.cart.isEmpty) {
          return Center(
            child: EmptyStateWidget(
              imagePath: Assets.icons.emptyState.path,
              title: AppStrings.noItemFound,
            ),
          );
        }

        return Column(
          children: [
            Expanded(child: _buildCartList()),
            const Divider(height: 1),
            _buildBillSummary(),
            _buildBottomActions(),
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // 📌 CART ITEMS LIST
  // ---------------------------------------------------------------------------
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
                      ? item.imageUrls!.first
                      : AppStrings.foodImageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.image_not_supported,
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
                          Builder(builder: (context) {
                            final menuItem = controller.menuList
                                .firstWhereOrNull((m) => m.id == item.id);
                            final hasMultiple =
                                (menuItem?.variants?.length ?? 0) > 1;

                            if (!hasMultiple) {
                              // Static display if no other variants
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  item.variant!.label!.capitalizeFirstLetter(),
                                  style: f12RegularGrey.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            }

                            return GestureDetector(
                              onTap: () {
                                if (menuItem != null) {
                                  controller.showVariantSelection(
                                      menuItem, item.variant);
                                }
                              },
                              child: HoverWidget(
                                builder: (isHovered) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isHovered
                                          ? AppColors.primary.withOpacity(0.15)
                                          : AppColors.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isHovered
                                            ? AppColors.primary.withOpacity(0.5)
                                            : AppColors.primary
                                                .withOpacity(0.2),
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
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        horizontalSpace4,
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 14,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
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

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        color: Colors.white,
        child: Column(
          children: [
            _row("Subtotal", "₹${subtotal.toStringAsFixed(2)}"),
            if (discount > 0) ...[
              verticalSpace5,
              _row("Discount", "- ₹${discount.toStringAsFixed(2)}",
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
                      // Show name dynamically. Append percentage if it's a percentage type for clarity,
                      // or just use name if strictly following "as it comes".
                      // Given the instruction "jo lable name ... aarhe h", we use charge.name.
                      // If the user wants percentage, it should ideally be in the name or we can append it dynamically.
                      // The screenshot showed "CGST (9%)". Let's try to match that dynamic format if possible,
                      // or just use name to be safe with "no static data".
                      // I'll add percentage if it is a percentage tax to follow the "waisa hi show krna h" (show like that)
                      // assuming the screenshot is the desired output but purely dynamic.
                      charge.type == 'percentage'
                          ? "${charge.name} (${charge.value}%)"
                          : (charge.name ?? ''),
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

  // ---------------------------------------------------------------------------
  // 📌 BOTTOM ACTIONS
  // ---------------------------------------------------------------------------
  Widget _buildBottomActions() {
    return Obx(() {
      double grandTotal = controller.grandTotal;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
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
                    labelText: "Discount",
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
            verticalSpace10,
            CompactTextField(
              controller: controller.userMobileController,
              labelText: "User Mobile (optional)",
              keyboardType: TextInputType.phone,
              maxLength: 10,
              prefixText: "+91 ",
            ),
            verticalSpace20,

            // Total and Proceed Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Total Payable",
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

  // ------------------ Reusable Row ------------------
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
