import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/views/mobile_cart.dart';

class ManualBillingMenuScreen extends GetView<ManualBillController> {
  const ManualBillingMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
        backgroundColor: Colors.grey.shade100,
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
  // 🔵 3. MENU GRID
  // ---------------------------------------------------------------------------
  Widget _buildMenuGrid() {
    return Obx(() {
      if (controller.menuList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return Expanded(
        child: Padding(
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
        ),
      );
    });
  }

  Widget _buildMenuItemCard(MenuItem item) {
    final price = item.variants?.first.price?.toInt() ?? 0;

    return Obx(() {
      final cartItem = controller.cart.firstWhereOrNull((c) => c.id == item.id);
      final qty = cartItem?.quantity ?? 0;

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
              height: 100, // <<---- IMAGE HEIGHT ADJUSTED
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

            /// TEXT + COUNTER
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name ?? "", style: f16BoldBlack),
                  verticalSpace5,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(text: "₹$price", style: f14BoldPrimary),
                        TextSpan(
                          text: " / ${item.variants?.first.label.toString()}",
                          style: f14RegularGrey,
                        ),
                      ],
                    ),
                  ),
                  verticalSpace10,
                  qty == 0
                      ? _buildAddButton(item)
                      : Center(
                          child: SizedBox(
                            height: 35,
                            child: ItemCounterButton(
                              quantity: qty,
                              onIncrement: (_) => controller.addItem(item),
                              onDecrement: (_) => controller.decreaseItem(item),
                            ),
                          ),
                        )
                ],
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _buildAddButton(item) {
    return GestureDetector(
      onTap: () => controller.addItem(item),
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
                      controller.placeOrder();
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

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.imageUrls?.first.toString() ?? "",
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    horizontalSpace6,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name ?? "", style: f16BoldBlack),
                        Row(
                          children: [
                            Text("x$qty", style: f12RegularGrey),
                            horizontalSpace8,
                            Text("₹${price * qty}", style: f12BoldPrimary),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: 40,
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
                )
              ],
            ),
          );
        },
      );
    });
  }
}
