import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class ManualBillingCartScreen extends GetView<ManualBillController> {
  const ManualBillingCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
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

            // ---- TOTAL + PAY BUTTON ----
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text("Total", style: f18BoldBlack),
                      horizontalSpace15,
                      Text(
                        "₹${controller.totalAmount}",
                        style: f18BoldPrimary,
                      )
                    ],
                  ),
                  verticalSpace10,
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      onPressed: () {},
                      text: "Proceed to Bill",
                    ),
                  )
                ],
              ),
            )
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // 📌 MOBILE CART LIST
  // ---------------------------------------------------------------------------
  Widget _buildCartList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: controller.cart.entries.map((e) {
        final item = e.value["item"];
        final qty = e.value["qty"] as int;
        final price = item.variants?.first.price?.toInt() ?? 0;

        final key = item.id ?? '';

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      item.imageUrls?.first ?? "",
                      width: 70,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  horizontalSpace10,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name ?? "", style: f16BoldBlack),
                      Text("₹$price ", style: f16BoldPrimary),
                    ],
                  ),
                ],
              ),
              Column(
                children: [
                  SizedBox(
                    height: 45,
                    width: 120,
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
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "x$qty  ",
                          style: f14RegularGrey,
                        ),
                        TextSpan(
                          text: "₹${price * qty}",
                          style: f16BoldPrimary,
                        ),
                      ],
                    ),
                  )
                ],
              )
            ],
          ),
        );
      }).toList(),
    );
  }
}
