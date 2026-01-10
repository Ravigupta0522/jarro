import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/common/widgets/filter_chip_widget.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/views/mobile_cart.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/manual_menu_card.dart';

class ManualBillingMenuScreen extends GetView<ManualBillController> {
  const ManualBillingMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Reset filters when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetFilters();
    });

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
          onChanged: controller.onSearchChanged,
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

      final selectedId = controller.selectedCategoryId.value;

      return SizedBox(
        height: 50,
        child: ListView.separated(
          key: ValueKey(selectedId),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.foodCategoryList.length + 1,
          separatorBuilder: (_, __) => horizontalSpace8,
          itemBuilder: (context, index) {
            String? catId;
            String catName;
            int itemCount = 0;

            if (index == 0) {
              catId = '';
              catName = "All";
              itemCount = controller.totalMenuItemCount.value;
            } else {
              final cat = controller.foodCategoryList[index - 1];
              catId = cat.id;
              catName = cat.name ?? "";
              itemCount = controller.categoryCounts[catId] ?? 0;
            }

            final isSelected = selectedId == catId;

            return CategoryFilterChip(
              label: catName,
              isSelected: isSelected,
              count: itemCount,
              selectedColor: AppColors.green,
              onTap: () => controller.selectCategory(catId, catName),
            );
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
      // Show loading indicator while fetching menu
      if (controller.loading.value) {
        return Center(child: Helpers.getLoadingWidget());
      }

      if (controller.menuList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      final cardWidth = Helpers.isMobile
          ? (Helpers.width - 48) / 2 // 16*3 spacing/padding
          : 180.0;

      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.start,
            spacing: 16,
            runSpacing: 16,
            children: controller.menuList.map((item) {
              return ManualMenuCard(
                  item: item, controller: controller, width: cardWidth);
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildRightCartPanel() {
    // Make cart panel width responsive
    final screenWidth = Get.width;
    final cartWidth =
        screenWidth > 1400 ? 350.0 : (screenWidth > 1200 ? 300.0 : 280.0);

    return Container(
      width: cartWidth,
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
            Text("Item Total: ₹${controller.totalItemAmount}",
                style: f18BoldPrimary),
            verticalSpace10,
            SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                    onPressed: controller.onProceedToBill,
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
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.restaurant,
                                size: 24, color: Colors.grey),
                          );
                        },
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
                                onTap: () =>
                                    controller.onCartVariantChange(item),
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
