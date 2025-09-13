import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartScreen extends GetView<UserOrderController> {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isShowAppBar: false,
      appBar: _buildAppBar(),
      body: _cartBody(),
      bottomNavigationBar: _bottomSummary(),
    );
  }

  // ------------------- App Bar -------------------
  AppBar _buildAppBar() {
    return AppBar(
      iconTheme: const IconThemeData(color: AppColors.white),
      title: const Align(
        alignment: Alignment.topLeft,
        child: Text(AppStrings.myCart, style: f20BoldWhite),
      ),
      centerTitle: false,
      backgroundColor: AppColors.green,
      elevation: 4,
      shadowColor: Colors.black26,
    );
  }

  // ------------------- Cart Body -------------------
  Widget _cartBody() {
    return Obx(() {
      if (controller.menuCartList.isEmpty) {
        return SizedBox(
          height: Get.height -
              kToolbarHeight -
              100, // screen height minus appbar+padding
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min, // important: content height
              mainAxisAlignment: MainAxisAlignment.center, // center vertically
              children: [
                const Icon(Icons.shopping_cart_outlined,
                    size: 80, color: AppColors.grey400),
                verticalSpace20,
                const Text(
                  AppStrings.yourBasketEmpty,
                  style: f16BoldGrey,
                ),
                verticalSpace10,
                TextButton(
                  onPressed: () {
                    Get.back();
                  },
                  child: const Text(
                    AppStrings.addSomeItems,
                    style: f14RegularGrey,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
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
                _cartItemsList(),
                verticalSpace10,
                _addMoreItemRow(),
                verticalSpace10,
                _addInstructionsButton(),
              ],
            ),
          ),
        ],
      );
    });
  }

  // ------------------- Cart Items List -------------------
  Widget _cartItemsList() {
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        // color: AppColors.grey300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _cartItemInfo(menuItem),
          _cartItemActions(menuItem),
        ],
      ),
    );
  }

  Widget _cartItemInfo(CartMenuItem menuItem) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(menuItem.name ?? '', style: f16BoldBlack),
        verticalSpace5,
        Text("🕒 ${menuItem.preparationTime} min", style: f14RegularGrey),
        verticalSpace5,
        if (menuItem.variant != null)
          Text(
            '${menuItem.variant?.label} ${menuItem.variant?.quantityDesc}',
            style: f14BoldBlack,
          ),
      ],
    );
  }

  Widget _cartItemActions(CartMenuItem menuItem) {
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
          style: f14BoldBlack,
        ),
      ],
    );
  }

  // ------------------- Add More Item Row -------------------
  Widget _addMoreItemRow() {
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
  Widget _addInstructionsButton() {
    return Obx(() {
      controller.updateUI.value;
      if (controller.instructionCntr.text.trim().isEmpty) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            OutlinedActionButton(
              label: AppStrings.addNote,
              icon: Icons.note_add_outlined,
              onPressed: _instructionBottomSheet,
            ),
          ],
        );
      }

      return GestureDetector(
        onTap: _instructionBottomSheet,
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
  Widget _bottomSummary() {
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
        _showUserDetailsDialog();
      },
      text: AppStrings.placeOrder,
      width: 180,
      height: 50,
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.white,
      rightIcon: Icons.arrow_forward_ios_outlined,
    );
  }

  void _showUserDetailsDialog() {
    Get.dialog(
      AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 💬 Info note at top
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "Please enter your ",
                  ),
                  TextSpan(
                    text: "WhatsApp number",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  TextSpan(
                    text: " to receive your bill.\n",
                  ),
                  TextSpan(
                    text:
                        'We don’t store or share it — it will be used only for this order.',
                  ),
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
              hintText: "WhatsApp Number",
              titleText: "WhatsApp Number",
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
  void _instructionBottomSheet() {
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
      backgroundColor: Colors.transparent,
    );
  }
}
