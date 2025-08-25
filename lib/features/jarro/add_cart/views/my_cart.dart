import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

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
        child: Text(AppStrings.myCart, style: f18BoldWhite),
      ),
      centerTitle: true,
      backgroundColor: AppColors.primary,
    );
  }

  // ------------------- Cart Body -------------------
  Widget _cartBody() {
    return ListView(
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
                _cartItemsList(),
                verticalSpace5,
                _addMoreItemRow(),
                verticalSpace20,
                _addInstructionsButton(),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ------------------- Cart Items List -------------------
  Widget _cartItemsList() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: controller.menuCartList.length,
      separatorBuilder: (_, __) => verticalSpace10,
      itemBuilder: (context, index) {
        return _cartItem(controller.menuCartList[index]);
      },
    );
  }

  Widget _cartItem(menuItem) {
    final variant = menuItem.variants != null && menuItem.variants!.isNotEmpty
        ? menuItem.variants!.first
        : null;
    final variantText =
        variant != null ? " (${variant.label} ${variant.quantityDesc})" : "";

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cartItemInfo(menuItem),
          _cartItemActions(menuItem, variant, variantText),
        ],
      ),
    );
  }

  Widget _cartItemInfo(menuItem) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("🟢", style: f14BoldBlack),
        horizontalSpace10,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(menuItem.name ?? '', style: f16BoldBlack),
            verticalSpace5,
            Text("🕒 ${menuItem.preparationTime} min", style: f12RegularGrey),
          ],
        ),
      ],
    );
  }

  Widget _cartItemActions(menuItem, variant, String variantText) {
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
          "₹${(variant?.price ?? menuItem.price ?? 0).toStringAsFixed(2)}$variantText",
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
          const Icon(Icons.add, color: AppColors.primary),
          horizontalSpace5,
          const Text(AppStrings.addmoreitem, style: f14RegularBlack),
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

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.notes, size: 20),
          horizontalSpace5,
          Expanded(
            child: GestureDetector(
              onTap: _instructionBottomSheet,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(AppStrings.noteForRestaurant,
                      style: f14RegularBlack),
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
          ),
        ],
      );
    });
  }

  // ------------------- Bottom Summary -------------------
  Widget _bottomSummary() {
    return Obx(() {
      final totalItems = controller.menuCartList
          .fold<int>(0, (sum, item) => sum + item.quantity);

      final totalPrice = controller.menuCartList.fold<double>(0, (sum, item) {
        final variantPrice = 0;
        // (item.variants != null && item.variants!.isNotEmpty)
        //     ? item.variants!.first.price ?? 0
        //     : item.price ?? 0;
        return sum + variantPrice * item.quantity;
      });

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
      width: 200,
      height: 50,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      rightIcon: Icons.arrow_forward_ios_outlined,
    );
  }

  void _showUserDetailsDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text(AppStrings.enterYourDetails, style: f20BoldBlack),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              textEditingController: controller.userNameController,
              hintText: AppStrings.userName,
              titleText: AppStrings.name,
              textCapitalization: TextCapitalization.words,
            ),
            verticalSpace20,
            AppTextField(
              textEditingController: controller.userMobileController,
              hintText: AppStrings.mobileNumber,
              titleText: AppStrings.mobileNumber,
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
            )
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
                  child: PrimaryButton(
                    text: AppStrings.save,
                    onPressed: () {
                      Get.back();
                      controller.updateUI.toggle();
                    },
                  ),
                ),
                horizontalSpace10,
                Expanded(
                  child: OutlinedPrimaryButton(
                    text: AppStrings.clear,
                    onPressed: () {
                      controller.instructionCntr.clear();
                      controller.updateUI.toggle();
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
