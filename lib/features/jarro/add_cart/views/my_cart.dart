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
        title: const Text(AppStrings.myCart, style: f18BoldWhite),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Obx(() {
            if (controller.menuCartList.isEmpty) {
              return const Center(
                child: Text(
                  AppStrings.yourBasketEmpty,
                  style: f16BoldBlack,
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
              child: Column(
                children: [
                  buildCartItems(),
                  verticalSpace5,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Icon(Icons.add, color: AppColors.primary),
                      horizontalSpace5,
                      const Text(AppStrings.addmoreitem,
                          style: f14RegularBlack),
                    ],
                  ),
                  verticalSpace20,
                  buildInstructionsSection(),
                ],
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: buildBottomSummary(),
    );
  }

  /// Cart Items List
  Widget buildCartItems() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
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
                  Text("₹${itemTotal.toStringAsFixed(2)}", style: f14BoldBlack),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildInstructionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          if (controller.instructionText.value.isEmpty) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  buildOutlinedButton(AppStrings.addNote,
                      Icons.note_add_outlined, _openInstructionBottomSheet),
                  horizontalSpace10,
                  buildOutlinedButton(
                      "Don't send cutlery", Icons.note_add_outlined, () {}),
                  horizontalSpace10,
                ],
              ),
            );
          } else {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.notes, size: 20),
                    horizontalSpace5,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(AppStrings.noteForRestaurant,
                              style: f14RegularBlack),
                          verticalSpace5,
                          GestureDetector(
                            onTap: () {
                              controller.instructionCntr.text =
                                  controller.instructionText.value;
                              _openInstructionBottomSheet();
                            },
                            child: Text(
                              controller.instructionText.value,
                              style: f14RegularGrey,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                verticalSpace20,
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      buildOutlinedButton(
                          "Button One", Icons.note_add_outlined, () {}),
                      horizontalSpace10,
                      buildOutlinedButton(
                          "Button Two", Icons.note_add_outlined, () {}),
                    ],
                  ),
                ),
              ],
            );
          }
        }),
      ],
    );
  }

  /// Bottom summary / total
  Widget buildBottomSummary() {
    return Obx(() {
      final totalItems = controller.menuCartList
          .fold<int>(0, (sum, item) => sum + item.quantity);
      final totalPrice = controller.menuCartList.fold<double>(
          0, (sum, item) => sum + (item.price ?? 0) * item.quantity);

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, -2))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("₹${totalPrice.toStringAsFixed(2)}\n$totalItems items",
                style: f16BoldBlack),
            RoundedButton(
              onPressed: () {
                Get.dialog(
                  AlertDialog(
                    title: const Text(AppStrings.enterYourDetails,
                        style: f20BoldBlack),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          textEditingController: controller.userNameController,
                          hintText: AppStrings.userName,
                          titleText: AppStrings.name,
                        ),
                        verticalSpace20,
                        AppTextField(
                          textEditingController:
                              controller.userMobileController,
                          hintText: AppStrings.mobileNumber,
                          titleText: AppStrings.mobileNumber,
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
                                      controller.userNameController.text.trim(),
                                      controller.userMobileController.text
                                          .trim()
                                    ]);
                                    Get.back();
                                    controller.placeOrder();
                                  },
                                  text: AppStrings.confirm,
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
    });
  }

  /// Helper: Outlined Button
  Widget buildOutlinedButton(
      String label, IconData icon, VoidCallback onPressed) {
    return OutlinedActionButton(label: label, icon: icon, onPressed: onPressed);
  }

  /// Open bottom sheet for instructions
  void _openInstructionBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.addInstructions, style: f18BoldBlack),
            verticalSpace10,
            AppTextField(
              textEditingController: controller.instructionCntr,
              hintText: AppStrings.writeInstructions,
              titleText: AppStrings.instructions,
              maxLines: 5,
            ),
            verticalSpace20,
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: AppStrings.save,
                    onPressed: () {
                      controller.instructionText.value =
                          controller.instructionCntr.text.trim();
                      Get.back();
                    },
                  ),
                ),
                horizontalSpace10,
                Expanded(
                  child: OutlinedPrimaryButton(
                    text: AppStrings.clear,
                    onPressed: () {
                      controller.instructionText.value = '';
                      controller.instructionCntr.clear();
                      Get.back();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
