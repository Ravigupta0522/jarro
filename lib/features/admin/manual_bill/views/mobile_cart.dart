import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class ManualBillingCartScreen extends GetView<ManualBillController> {
  const ManualBillingCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (controller.cart.isEmpty) {
          return const Center(
            child: Text(
              "Your cart is empty",
              style: f18BoldBlack,
            ),
          );
        }

        return Column(
          children: [
            Expanded(child: _buildCartList()),
            const Divider(height: 1),

            _buildBillSummary(),

            // ---- BUTTON ----
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  onPressed: () {
                    // Mobile cart - directly place order
                    controller.createManualBilling();
                  },
                  text: "Proceed to Bill",
                ),
              ),
            ),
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
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.cart.length,
        itemBuilder: (_, index) {
          final item = controller.cart[index];

          final qty = item.quantity;
          final price = item.price.toInt();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // LEFT SIDE — IMAGE
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item.imageUrls?.first.toString() ?? "",
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    horizontalSpace8,

                    // MIDDLE — DETAILS (Flexible)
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

                          // Variant Chip (Clickable)
                          if (item.variant != null)
                            GestureDetector(
                              onTap: () {
                                // Get original menu item to show all variants
                                final menuItem =
                                    controller.menuList.firstWhereOrNull(
                                  (m) => m.id == item.id,
                                );
                                // Only show variant sheet if multiple variants
                                if (menuItem != null &&
                                    menuItem.variants != null &&
                                    menuItem.variants!.length > 1) {
                                  _showVariantBottomSheet(
                                      menuItem, item.variant);
                                }
                              },
                              child: Container(
                                margin:
                                    const EdgeInsets.only(top: 4, bottom: 2),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.3),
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
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    // Only show dropdown arrow if multiple variants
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
                              ),
                            ),

                          Text("₹$price", style: f14BoldPrimary),
                        ],
                      ),
                    ),

                    horizontalSpace8,

                    // RIGHT SIDE — COUNTER + TOTAL
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 35,
                          width: 80,
                          child: ItemCounterButton(
                            quantity: qty,
                            onIncrement: (newQty) => controller.addItem(
                              MenuItem(
                                id: item.id,
                                name: item.name,
                                imageUrls: item.imageUrls,
                                variants: item.variant != null
                                    ? [item.variant!]
                                    : null,
                              ),
                            ),
                            onDecrement: (newQty) => controller.decreaseItem(
                              MenuItem(
                                id: item.id,
                                name: item.name,
                                imageUrls: item.imageUrls,
                                variants: item.variant != null
                                    ? [item.variant!]
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        verticalSpace5,
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "x$qty  ",
                                style: f12RegularGrey,
                              ),
                              TextSpan(
                                text: "₹${price * qty}",
                                style: f14BoldPrimary,
                              ),
                            ],
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
              // Divider (except for last item)
              if (index < controller.cart.length - 1)
                Divider(
                  height: 1,
                  thickness: 1,
                  color: Colors.grey.shade200,
                  indent: 16,
                  endIndent: 16,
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
      double subtotal = controller.cart.fold(
          0,
          (sum, item) =>
              sum + (item.price.toDouble()) * item.quantity.toDouble());
      double discount = 0; // UI only – later API se
      double gst = subtotal * 0.05; // 5% GST example
      double serviceCharge = subtotal * 0.02; // 2% Service Charge
      double grandTotal = subtotal - discount + gst + serviceCharge;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        color: Colors.white,
        child: Column(
          children: [
            _row("Subtotal", "₹${subtotal.toStringAsFixed(2)}"),
            verticalSpace5,
            _row("Discount", "- ₹${discount.toStringAsFixed(2)}",
                valueColor: AppColors.green),
            verticalSpace5,
            _row("GST (5%)", "₹${gst.toStringAsFixed(2)}"),
            verticalSpace5,
            _row("Service Charge (2%)", "₹${serviceCharge.toStringAsFixed(2)}"),
            verticalSpace5,
            Divider(color: AppColors.grey.withOpacity(.3)),
            verticalSpace10,
            _row("Total Payable", "₹${grandTotal.toStringAsFixed(2)}",
                isBold: true, fontSize: 17),
          ],
        ),
      );
    });
  }

  // Show variant selection bottom sheet
  void _showVariantBottomSheet(MenuItem item, MenuVariants? currentVariant) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Select Variant",
                  style: f18BoldBlack,
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            verticalSpace10,
            Text(
              item.name ?? "",
              style: f16RegularGrey,
            ),
            verticalSpace20,

            // Variant List
            ...?item.variants?.map((variant) {
              final isSelected = currentVariant?.label == variant.label;

              return GestureDetector(
                onTap: () {
                  // Check if item is already in cart
                  final cartItem = controller.cart.firstWhereOrNull(
                    (c) => c.id == item.id,
                  );

                  if (cartItem != null) {
                    // Change variant in cart
                    controller.changeVariant(item.id!, variant);
                  } else {
                    // Add item with selected variant
                    controller.addItem(
                      MenuItem(
                        id: item.id,
                        name: item.name,
                        imageUrls: item.imageUrls,
                        variants: [variant],
                      ),
                    );
                  }

                  Get.back();
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSelected ? AppColors.primary : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            variant.label ?? "",
                            style: f16BoldBlack.copyWith(
                              color:
                                  isSelected ? AppColors.primary : Colors.black,
                            ),
                          ),
                          if (variant.quantityDesc != null)
                            Text(
                              variant.quantityDesc!,
                              style: f12RegularGrey,
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "₹${variant.price?.toInt() ?? 0}",
                            style: f16BoldPrimary,
                          ),
                          if (isSelected)
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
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
