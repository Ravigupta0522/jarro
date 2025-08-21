import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class CartScreen extends GetView<UserOrderController> {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isUserApp: true,
      isShowAppBar: false,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: AppColors.white),
        title: const Text(
          "My Cart",
          style: f18BoldWhite,
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),

      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Obx(() {
            if (controller.menuCartList.isEmpty) {
              return const Center(
                child: Text(
                  "Your basket is empty 🛒",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              );
            }

            return Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ListView.separated(
                physics:
                    const NeverScrollableScrollPhysics(), // let outer scroll handle it
                shrinkWrap: true,
                itemCount: controller.menuCartList.length,
                separatorBuilder: (_, __) => verticalSpace10,
                itemBuilder: (context, index) {
                  final menuItem = controller.menuCartList[index];
                  final itemTotal = (menuItem.price ?? 0) * menuItem.quantity;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Item name + prep time
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("🟢", style: f14BoldBlack),
                            horizontalSpace10,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(menuItem.name!, style: f16BoldBlack),
                                verticalSpace5,
                                Text("🕒 ${menuItem.preparationTime} min",
                                    style: f12RegularGrey),
                              ],
                            ),
                          ],
                        ),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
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
                            verticalSpace5,
                            Text("₹${itemTotal.toStringAsFixed(2)}",
                                style: f14BoldBlack),
                          ],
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

      // bottom total summary
      bottomNavigationBar: Obx(() {
        final totalItems = controller.menuCartList
            .fold<int>(0, (sum, item) => sum + (item.quantity));
        final totalPrice = controller.menuCartList.fold<double>(
            0, (sum, item) => sum + (item.price ?? 0) * (item.quantity));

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
                  Get.dialog(
                    AlertDialog(
                      title: const Text(
                        "Enter your Details",
                        style: f20BoldBlack,
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppTextField(
                            textEditingController:
                                controller.userNameController,
                            hintText: 'Enter your name',
                            titleText: 'Name',
                          ),
                          verticalSpace20,
                          AppTextField(
                            textEditingController:
                                controller.userMobileController,
                            hintText: 'Enter your mobile number',
                            titleText: 'Mobile Number',
                            keyboardType: TextInputType.phone,
                          ),
                          verticalSpace20,
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 50,
                                  child: PrimaryButton(
                                    onPressed: () {
                                      StorageService().setUserInfo([
                                        controller.userNameController.text
                                            .trim(),
                                        controller.userMobileController.text
                                            .trim()
                                      ]);
                                      Get.back();
                                      controller.placeOrder();
                                    },
                                    text: "Confirm",
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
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
