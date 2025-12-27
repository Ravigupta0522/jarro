import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class ManualOrderPreviewDialog extends GetView<ManualBillController> {
  const ManualOrderPreviewDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: Helpers.isMobile ? Helpers.width * 0.9 : 500,
        constraints: BoxConstraints(
          maxHeight: Helpers.height * 0.85,
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Order Preview", style: f20BoldBlack),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const Divider(),
            verticalSpace10,

            // Table Info (Fixed)
            _buildTableInfo(),
            verticalSpace15,

            // Scrollable Section (Customer Details + Cart Items)
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Details Section
                    _buildUserDetailsSection(),
                    verticalSpace15,

                    // Cart Items
                    const Text("Order Items", style: f16BoldBlack),
                    verticalSpace10,
                    _buildCartList(),
                  ],
                ),
              ),
            ),
            verticalSpace10,

            // Total (Fixed at bottom)
            const Divider(),
            verticalSpace10,
            _buildTotalSection(),
            verticalSpace15,

            // Place Order Button (Fixed at bottom)
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                onPressed: () {
                  Get.back(); // Close dialog
                  controller.createManualBilling();
                },
                text: "Place Order",
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.table_restaurant,
              color: AppColors.primary, size: 24),
          horizontalSpace10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.selectedTable.value?.tableNumber ?? "Table",
                  style: f16BoldBlack,
                ),
                Text(
                  "Location: ${controller.selectedTable.value?.location ?? 'N/A'}",
                  style: f12RegularGrey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDetailsSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Customer Details", style: f14BoldBlack),
          verticalSpace10,

          // Name Field
          TextField(
            controller: controller.userNameController,
            decoration: InputDecoration(
              labelText: "Customer Name",
              hintText: "Enter customer name (optional)",
              prefixIcon: const Icon(Icons.person_outline, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          verticalSpace10,

          // Mobile Field
          TextField(
            controller: controller.userMobileController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: InputDecoration(
              labelText: "Mobile Number",
              hintText: "Enter mobile number (optional)",
              prefixIcon: const Icon(Icons.phone_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              counterText: "",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return Obx(() {
      if (controller.cart.isEmpty) {
        // Auto-close dialog if cart becomes empty
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.isDialogOpen ?? false) {
            Get.back();
          }
        });
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 10),
              Text("Cart is empty", style: f14RegularGrey),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.cart.length,
        separatorBuilder: (_, __) => Divider(color: Colors.grey.shade200),
        itemBuilder: (_, index) {
          final item = controller.cart[index];
          return _buildCartItem(item);
        },
      );
    });
  }

  Widget _buildCartItem(CartMenuItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              item.imageUrls?.first ?? "",
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: Colors.grey.shade200,
                child: const Icon(Icons.fastfood, color: Colors.grey),
              ),
            ),
          ),
          horizontalSpace10,

          // Item Details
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
                verticalSpace3,
                Row(
                  children: [
                    Text(
                      "₹${item.price.toInt()}",
                      style: f12RegularGrey,
                    ),
                    horizontalSpace5,
                    if (item.variant != null)
                      GestureDetector(
                        onTap: () {
                          // Get original menu item to show all variants
                          final menuItem = controller.menuList.firstWhereOrNull(
                            (m) => m.id == item.id,
                          );
                          if (menuItem != null) {
                            _showVariantBottomSheet(menuItem, item.variant);
                          }
                        },
                        child: Container(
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
                                item.variant!.label ?? "",
                                style: f10RegularGrey.copyWith(
                                    color: AppColors.primary),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.arrow_drop_down,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          horizontalSpace10,

          // Quantity Controls & Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Quantity Counter
              Container(
                height: 32,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Decrease Button
                    InkWell(
                      onTap: () {
                        final menuItem = controller.menuList.firstWhereOrNull(
                          (m) => m.id == item.id,
                        );
                        if (menuItem != null) {
                          controller.decreaseItem(menuItem);
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.remove,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    // Quantity Display
                    Container(
                      constraints: const BoxConstraints(minWidth: 32),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '${item.quantity}',
                        style: f14BoldPrimary,
                      ),
                    ),

                    // Increase Button
                    InkWell(
                      onTap: () {
                        final menuItem = controller.menuList.firstWhereOrNull(
                          (m) => m.id == item.id,
                        );
                        if (menuItem != null) {
                          controller.addItem(menuItem);
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.add,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              verticalSpace5,

              // Total Price
              Text(
                "₹${(item.price.toInt() * item.quantity)}",
                style: f14BoldPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSection() {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Total Amount", style: f18BoldBlack),
          Text(
            "₹${controller.totalAmount}",
            style: f18BoldPrimary,
          ),
        ],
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
                  // Change variant in cart
                  controller.changeVariant(item.id!, variant);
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
                            variant.label?.capitalizeFirstLetter() ?? "",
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
}
