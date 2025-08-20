import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class CartScreen extends GetView<UserOrderController> {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isUserApp: true,
      // isShowAppBar: false,

      body: Obx(() {
        if (controller.menuCartList.isEmpty) {
          return const Center(
            child: Text(
              "Your basket is empty 🛒",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(10),
          itemCount: controller.menuCartList.length,
          separatorBuilder: (_, __) => verticalSpace10,
          itemBuilder: (context, index) {
            final menuItem = controller.menuCartList[index];
            final itemTotal = (menuItem.price ?? 0) * (menuItem.quantity ?? 0);

            return Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Container(
                child: Padding(
                  padding:
                      const EdgeInsets.only(top: 10, bottom: 10, right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // left side

                          Row(
                            // mainAxisAlignment: MainAxisAlignment.start
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text("🟢", style: f14BoldBlack),
                              ),
                              horizontalSpace10,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(menuItem.name!, style: f16BoldBlack),
                                  verticalSpace5,
                                  Text(
                                    "🕒 ${menuItem.preparationTime} min",
                                    style: f12RegularGrey,
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // right side counter
                          SizedBox(
                            width: 90,
                            height: 30,
                            child: ItemCounterButton(
                              quantity: menuItem.quantity,
                              onIncrement: (qty) {
                                menuItem.quantity = qty;
                                controller.menuCartList.refresh();
                              },
                              onDecrement: (qty) {
                                if (qty == 0) {
                                  controller.menuCartList.remove(menuItem);
                                } else {
                                  menuItem.quantity = qty;
                                  controller.menuCartList.refresh();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "₹${itemTotal.toStringAsFixed(2)}",
                          style: f14BoldBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),

      // bottom total summary
      bottomNavigationBar: Obx(() {
        final totalItems = controller.menuCartList
            .fold<int>(0, (sum, item) => sum + (item.quantity ?? 0));
        final totalPrice = controller.menuCartList.fold<double>(
            0, (sum, item) => sum + (item.price ?? 0) * (item.quantity ?? 0));

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, -2),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹${totalPrice.toStringAsFixed(2)}\n$totalItems items",
                  style: f16BoldBlack),
              // PrimaryButton(onPressed: () {}, text: "Place Order")
              RoundedButton(
                onPressed: () {
                  controller.placeOrder();
                },
                text: AppStrings.placeOrder,
                width: 200,
                height: 50,
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                rightIcon: Icons.arrow_forward_ios_outlined,
              )
            ],
          ),
        );
      }),
    );
  }
}
