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
            ? FloatingActionButton(onPressed: () {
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

      return Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: controller.menuList.length,
          gridDelegate: Helpers.isMobile
              ? const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 📱 Mobile – always 2 items
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.72,
                )
              : const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 150, // 💻 Desktop – auto responsive
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
          itemBuilder: (ctx, i) {
            return _buildMenuItemCard(controller.menuList[i]);
          },
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 🔵 4. ITEM CARD
  // ---------------------------------------------------------------------------
  Widget _buildMenuItemCard(MenuItem item) {
    final key = item.id ?? "";
    final price = item.variants?.first.price?.toInt() ?? 0;

    return Obx(() {
      final qty = key.isEmpty ? 0 : controller.cart[key]?['qty'] ?? 0;

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.network(
                  item.imageUrls?.first ?? "",
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),

            /// TEXT + BUTTONS
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? "",
                    style: f16BoldBlack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  verticalSpace5,

                  Text("₹$price", style: f14BoldPrimary),
                  verticalSpace10,

                  /// ADD / COUNTER BUTTON
                  qty == 0
                      ? _buildAddButton(item)
                      : SizedBox(
                          height: 35,
                          width: double.infinity,
                          child: ItemCounterButton(
                            quantity: qty,
                            onIncrement: (newQty) {
                              controller.addItem(item);
                            },
                            onDecrement: (newQty) {
                              controller.decreaseItem(item);
                            },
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

  // ---------------------------------------------------------------------------
  // 🔵 5. ADD BUTTON
  // ---------------------------------------------------------------------------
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

  // ---------------------------------------------------------------------------
  // 🔵 7. DESKTOP RIGHT CART PANEL
  // ---------------------------------------------------------------------------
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
                child: PrimaryButton(onPressed: () {}, text: "Proceed to Bill"))
          ],
        );
      }),
    );
  }

  Widget _buildCartList() {
    return ListView(
      children: controller.cart.entries.map((e) {
        final item = e.value["item"];
        final qty = e.value["qty"] as int;
        final price = item.variants?.first.price?.toInt() ?? 0;
        final key = item.id ?? '';

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.imageUrls?.first ?? "",
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      horizontalSpace6,
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name ?? "", style: f16BoldBlack),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text("x$qty", style: f12RegularGrey),
                                horizontalSpace8,
                                Text("₹${price * qty}", style: f12BoldPrimary),
                              ],
                            ),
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
                        if (key.isNotEmpty) controller.addItem(item);
                      },
                      onDecrement: (newQty) {
                        if (key.isNotEmpty) controller.decreaseItem(item);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
