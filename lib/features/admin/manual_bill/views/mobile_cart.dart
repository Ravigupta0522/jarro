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
                  onPressed: () {},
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

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // LEFT SIDE — IMAGE + DETAILS
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item.imageUrls?.first.toString() ?? "",
                        width: 70,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    horizontalSpace10,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name ?? "", style: f14BoldBlack),
                        Text("₹$price", style: f14BoldPrimary),
                      ],
                    ),
                  ],
                ),

                // RIGHT SIDE — COUNTER + TOTAL
                Column(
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
                            variants:
                                item.variant != null ? [item.variant!] : null,
                          ),
                        ),
                        onDecrement: (newQty) => controller.decreaseItem(
                          MenuItem(
                            id: item.id,
                            name: item.name,
                            imageUrls: item.imageUrls,
                            variants:
                                item.variant != null ? [item.variant!] : null,
                          ),
                        ),
                      ),
                    ),
                    verticalSpace3,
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
