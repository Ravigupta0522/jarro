import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/views/mobile_cart.dart';
import 'package:vfoods/features/admin/manual_bill/views/manual_order_preview_dialog.dart';

class ManualBillingMenuScreen extends GetView<ManualBillController> {
  const ManualBillingMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildSearchBar(),
                        _buildCategoryList(),
                        Expanded(child: _buildMenuGrid()),
                      ],
                    ),
                  ),
                  if (Helpers.isDesktop) _buildRightCartPanel(),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Helpers.isMobile
            ? FloatingActionButton(
                child: const Icon(Icons.shopping_cart_rounded),
                onPressed: () {
                  Get.to(() => const ManualBillingCartScreen());
                })
            : const SizedBox());
  }

  // ---------------------------------------------------------------------------
  // 🔵 2. SEARCH BAR
  // ---------------------------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        height: 50,
        child: TextField(
          onChanged: (v) {
            controller.searchQuery.value = v;
            controller.getMenuList();
          },
          decoration: InputDecoration(
            hintText: "Search food...",
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 🔵 3. CATEGORY LIST
  // ---------------------------------------------------------------------------
  Widget _buildCategoryList() {
    return Obx(() {
      if (controller.foodCategoryList.isEmpty) return const SizedBox();

      return SizedBox(
        height: 50,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.foodCategoryList.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            String? catId;
            String catName;

            if (index == 0) {
              catId = '';
              catName = "All";
            } else {
              final cat = controller.foodCategoryList[index - 1];
              catId = cat.id;
              catName = cat.name ?? "";
            }

            final isSelected = controller.selectedCategoryId.value == catId;

            return Obx(() {
              // Re-calculate count inside Obx to update when cart changes
              int currentCount = 0;
              if (index == 0) {
                currentCount =
                    controller.cart.fold(0, (sum, item) => sum + item.quantity);
              } else {
                currentCount = controller.cart
                    .where((item) => item.categoryId == catId)
                    .fold(0, (sum, item) => sum + item.quantity);
              }

              return GestureDetector(
                onTap: () {
                  controller.selectedCategoryId.value = catId!;
                  controller.getMenuList(
                    categoryId: catId.isEmpty ? null : catId,
                  );
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        catName,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (currentCount > 0)
                      Positioned(
                        top: -5,
                        right: -5,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Center(
                            child: Text(
                              '$currentCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            });
          },
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 🔵 3. MENU GRID
  // ---------------------------------------------------------------------------
  Widget _buildMenuGrid() {
    return Obx(() {
      if (controller.menuList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: GridView.builder(
          itemCount: controller.menuList.length,
          gridDelegate: Helpers.isMobile
              ? const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.82,
                )
              : const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.82, // Desktop के लिए बेहतर ratio
                ),
          itemBuilder: (ctx, i) {
            return _buildMenuItemCard(controller.menuList[i]);
          },
        ),
      );
    });
  }

  Widget _buildMenuItemCard(MenuItem item) {
    return Obx(() {
      final cartItem = controller.cart.firstWhereOrNull((c) => c.id == item.id);
      final qty = cartItem?.quantity ?? 0;

      // Current selected variant (from cart or default first)
      final selectedVariant = cartItem?.variant ?? item.variants?.first;
      final price = selectedVariant?.price?.toInt() ?? 0;

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 100,
              width: double.infinity,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.network(
                  item.imageUrls?.first ?? "",
                  fit: BoxFit.cover,
                ),
              ),
            ),

            /// TEXT + VARIANT + COUNTER
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name ?? "",
                      style: f14BoldBlack,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Variant Dropdown
                    if (item.variants != null && item.variants!.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          // Only show variant sheet if multiple variants
                          if (item.variants!.length > 1) {
                            _showVariantBottomSheet(item, selectedVariant);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "₹$price",
                                style: f12BoldPrimary,
                              ),
                              const Text(
                                " / ",
                                style:
                                    TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                              Flexible(
                                child: Text(
                                  selectedVariant?.label ?? "",
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 2),
                              // Only show dropdown arrow if multiple variants
                              if (item.variants!.length > 1)
                                const Icon(
                                  Icons.arrow_drop_down,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                        ),
                      ),

                    const Spacer(),
                    qty == 0
                        ? _buildAddButton(item)
                        : Center(
                            child: SizedBox(
                              height: 32,
                              child: ItemCounterButton(
                                quantity: qty,
                                onIncrement: (_) => controller.addItem(item),
                                onDecrement: (_) =>
                                    controller.decreaseItem(item),
                              ),
                            ),
                          )
                  ],
                ),
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _buildAddButton(item) {
    return GestureDetector(
      onTap: () {
        // If item has only one variant, add directly
        // If multiple variants, show variant selection sheet
        if (item.variants != null && item.variants!.length > 1) {
          _showVariantBottomSheet(item, item.variants?.first);
        } else {
          controller.addItem(item);
        }
      },
      child: Container(
        height: 35,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            "Add",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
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
                        categoryId: item
                            .categoryId, // item here is MenuItem, so this is correct (Category?)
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

  Widget _buildRightCartPanel() {
    return Container(
      width: 350,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        if (controller.cart.isEmpty) {
          return const Center(child: Text("Cart is empty"));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Your Cart", style: f20BoldBlack),
            verticalSpace10,
            Expanded(child: _buildCartList()),
            const Divider(),
            Text("Total: ₹${controller.totalAmount}", style: f18BoldPrimary),
            verticalSpace10,
            SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                    onPressed: () {
                      // Desktop: Show preview dialog
                      // Mobile: Direct order placement
                      if (Helpers.isDesktop) {
                        Get.dialog(const ManualOrderPreviewDialog());
                      } else {
                        controller.createManualBilling();
                      }
                    },
                    text: "Proceed to Bill"))
          ],
        );
      }),
    );
  }

  Widget _buildCartList() {
    return Obx(() {
      return ListView.builder(
        itemCount: controller.cart.length,
        itemBuilder: (_, index) {
          final item = controller.cart[index];

          final qty = item.quantity;
          final price = item.price.toInt();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.imageUrls?.first.toString() ?? "",
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    horizontalSpace6,

                    // Item details (Flexible)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name ?? "",
                            style: f14BoldBlack,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          verticalSpace3,
                          Row(
                            children: [
                              Text("x$qty", style: f12RegularGrey),
                              horizontalSpace8,
                              Text("₹${price * qty}", style: f12BoldPrimary),
                              horizontalSpace5,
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
                                  margin: const EdgeInsets.only(top: 4),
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
                            ],
                          ),
                        ],
                      ),
                    ),

                    horizontalSpace6,

                    // Counter button
                    SizedBox(
                      height: 35,
                      width: 80,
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
                              categoryId: item.categoryId != null
                                  ? Category(id: item.categoryId)
                                  : null,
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
                              categoryId: item.categoryId != null
                                  ? Category(id: item.categoryId)
                                  : null,
                            ),
                          );
                        },
                      ),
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
                ),
            ],
          );
        },
      );
    });
  }
}
