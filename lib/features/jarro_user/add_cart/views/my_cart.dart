import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartScreen extends GetView<UserOrderController> {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Basket"),
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        elevation: 1,
      ),
      body: cartBody(),
      bottomNavigationBar: bottomSummary(),
    );
  }

  Widget cartBody() {
    return Obx(() {
      if (controller.menuCartList.isEmpty) {
        return Scaffold(
          body: SizedBox(
            height: Get.height - kToolbarHeight - 100,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shopping_cart_outlined,
                      size: 80, color: AppColors.grey400),
                  verticalSpace20,
                  const Text(
                    AppStrings.yourBasketEmpty,
                    style: f16BoldGrey,
                  ),
                  verticalSpace5,
                  TextButton(
                    onPressed: () {
                      Get.back();
                    },
                    child: const Text(
                      AppStrings.addSomeItems,
                      style: f14RegularPrimary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          const CartAppBar(
            title: "Your Basket",
            subtitle: "Almost there! Ready to checkout?",
          ),
          SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  cartItemsList(),
                  verticalSpace15,
                  addMoreItemRow(),
                  verticalSpace10,
                  addInstructionsButton(),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  // ------------------- Cart Items List -------------------
  Widget cartItemsList() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: controller.menuCartList.length,
      separatorBuilder: (_, __) => verticalSpace15,
      itemBuilder: (context, index) {
        return _cartItem(controller.menuCartList[index]);
      },
    );
  }

  Widget _cartItem(CartMenuItem menuItem) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          cartItemInfo(menuItem),
          cartItemActions(menuItem),
        ],
      ),
    );
  }

  Widget cartItemInfo(CartMenuItem menuItem) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(menuItem.name!.capitalizeFirstLetter(), style: f16BoldBlack),
            verticalSpace5,
            Text("${AppStrings.preparedIn} ${menuItem.preparationTime} min",
                style: f14RegularGrey),
            verticalSpace5,
            if (menuItem.variant != null)
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          "${menuItem.variant!.label?.capitalizeFirstLetter()} ",
                      style: f15BoldBlack.copyWith(color: Colors.black54),
                    ),
                    const TextSpan(
                        text: AppStrings.slash, style: f15RegularGrey),
                    TextSpan(
                      text:
                          " ${menuItem.variant!.quantityDesc?.capitalizeFirstLetter()}",
                      style: f15BoldBlack.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              )
          ],
        ),
      ],
    );
  }

  Widget cartItemActions(CartMenuItem menuItem) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 90,
          height: 35,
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
        Text(
          "₹${((menuItem.price) * (menuItem.quantity)).toStringAsFixed(2)}",
          style: f15BoldBlack,
        ),
      ],
    );
  }

  // ------------------- Add More Item Row -------------------
  Widget addMoreItemRow() {
    return GestureDetector(
      onTap: () => Get.back(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.add, color: AppColors.green),
          ),
          horizontalSpace5,
          Text(AppStrings.addMoreItems,
              style: f14BoldBlack.copyWith(color: AppColors.green)),
        ],
      ),
    );
  }

  // ------------------- Add Instructions Button -------------------
  Widget addInstructionsButton() {
    return Obx(() {
      controller.updateUI.value;
      if (controller.instructionCntr.text.trim().isEmpty) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            OutlinedActionButton(
              label: AppStrings.addNote,
              icon: Icons.note_add_outlined,
              onPressed: instructionBottomSheet,
            ),
          ],
        );
      }

      return GestureDetector(
        onTap: instructionBottomSheet,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.noteForRestaurant,
                  style: f14BoldBlack.copyWith(color: AppColors.black60)),
              verticalSpace5,
              Text(
                controller.instructionCntr.text,
                style: f14RegularGrey,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    });
  }

  // ------------------- Bottom Summary -------------------
  Widget bottomSummary() {
    return Obx(() {
      final totalPrice = controller.menuCartList.fold<double>(0, (sum, item) {
        return sum + (item.price * item.quantity);
      });

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 8, offset: Offset(0, -3))
          ],
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "₹${totalPrice.toStringAsFixed(2)} • ${controller.menuCartList.length} item(s)",
              style: f16BoldBlack,
            ),
            _placeOrderButton(),
          ],
        ),
      );
    });
  }

  Widget _placeOrderButton() {
    return RoundedButton(
      onPressed: () {
        if (controller.menuCartList.isEmpty) {
          Helpers.showSnackBar(AppStrings.yourBasketEmpty);
          return;
        }
        showUserDetailsDialog();
      },
      text: AppStrings.placeOrder,
      buttonTextStyle: f14BoldWhite,
      width: 180,
      height: 50,
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.white,
      rightIcon: Icons.arrow_forward_ios_outlined,
    );
  }

  void showUserDetailsDialog() {
    Get.dialog(
      AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: AppStrings.enterYour),
                  TextSpan(
                    text: AppStrings.whatsAppNumber,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  TextSpan(text: AppStrings.toReceiveBill),
                  TextSpan(text: AppStrings.whatsAppNumberHint),
                ],
              ),
              textAlign: TextAlign.center,
              style: f14RegularGrey,
            ),
            verticalSpace20,
            AppTextField(
              textEditingController: controller.userNameController,
              hintText: AppStrings.name,
              titleText: AppStrings.name,
              textCapitalization: TextCapitalization.words,
            ),
            verticalSpace20,
            AppTextField(
              textEditingController: controller.userMobileController,
              hintText: AppStrings.whatsAppNumber,
              titleText: AppStrings.whatsAppNumber,
              keyboardType: TextInputType.phone,
              textMaxLength: 10,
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
                          controller.userMobileController.text.trim()
                        ]);
                        Get.back();
                        controller.placeOrder();
                      },
                      text: AppStrings.confirm,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ------------------- Bottom Sheet for Instructions -------------------
  void instructionBottomSheet() {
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
                  child: OutlinedPrimaryButton(
                    borderColor: AppColors.green,
                    text: AppStrings.clear,
                    onPressed: () {
                      controller.instructionCntr.clear();
                      controller.updateUI.toggle();
                      Get.back();
                    },
                  ),
                ),
                horizontalSpace10,
                Expanded(
                  child: PrimaryButton(
                    backgroundColor: AppColors.green,
                    text: AppStrings.save,
                    onPressed: () {
                      Get.back();
                      controller.updateUI.toggle();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
    );
  }
}

class CartAppBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  const CartAppBar({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: AppColors.black),
            ),
          ),
          horizontalSpace15,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: f20BoldBlack),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: f14RegularGrey.copyWith(color: AppColors.black60),
                ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shopping_cart, color: AppColors.black),
          )
        ],
      ),
    );
  }
}
