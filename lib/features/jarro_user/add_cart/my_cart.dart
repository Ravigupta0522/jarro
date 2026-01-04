import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

import '../user_widgets/user_common_appbar.dart';

class MyCartScreen extends GetView<UserOrderController> {
  const MyCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      body: cartBody(),
      bottomNavigationBar: bottomSummary(),
    );
  }

  UserCommonAppBar appBar() {
    return const UserCommonAppBar(
      title: "My Cart",
      backgroundColor: AppColors.green,
    );
  }

  Widget cartBody() {
    return Obx(() {
      if (controller.menuCartList.isEmpty) {
        return emptyCart();
      }

      return Column(
        children: [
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

  Widget emptyCart() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            Assets.lottie.emptyCart.path,
            width: 100,
            height: 100,
            repeat: true,
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.yourBasketEmpty,
            style: f16BoldGrey,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: Get.back,
            child: const Text(
              AppStrings.addSomeItems,
              style: f14RegularPrimary,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------- Cart Items List -------------------
  Widget cartItemsList() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: controller.menuCartList.length,
      separatorBuilder: (_, __) => verticalSpace12,
      itemBuilder: (context, index) {
        final menuItem = controller.menuCartList[index];
        String? imageUrl =
            (menuItem.imageUrls != null && menuItem.imageUrls!.isNotEmpty)
                ? menuItem.imageUrls!.first
                : null;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        Assets.icons.pizza.path,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
              ),
              horizontalSpace12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menuItem.name?.capitalizeFirstLetter() ?? '',
                      style: f16BoldBlack,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                        "${AppStrings.preparedIn} ${menuItem.preparationTime} min",
                        style: f14RegularGrey),
                    verticalSpace5,
                    if (menuItem.variant != null)
                      _buildVariantSection(menuItem),
                    verticalSpace5,
                    Text(
                      "₹${menuItem.price.toStringAsFixed(2)}",
                      style: f15BoldBlack.copyWith(color: AppColors.green),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    width: 70,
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
                    "Total: ₹${(menuItem.price * menuItem.quantity).toStringAsFixed(2)}",
                    style: f14BoldBlack,
                  ),
                ],
              ),
            ],
          ),
        );
      },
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

  // ------------------- Variant Section -------------------
  Widget _buildVariantSection(CartMenuItem menuItem) {
    // Check if the original menu item has multiple variants
    final originalMenuItem =
        controller.menuList.firstWhereOrNull((item) => item.id == menuItem.id);
    final hasMultipleVariants = originalMenuItem?.variants != null &&
        originalMenuItem!.variants!.length > 1;

    if (hasMultipleVariants) {
      // Show editable variant with green background and edit icon
      return GestureDetector(
        onTap: () => controller.openVariantSheetForCartItem(menuItem),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.green.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${menuItem.variant!.label} / ${menuItem.variant!.quantityDesc}",
                style: f14RegularGrey.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              horizontalSpace4,
              const Icon(
                Icons.edit_outlined,
                size: 14,
                color: AppColors.green,
              ),
            ],
          ),
        ),
      );
    } else {
      // Show simple text for single variant items
      return Text(
        "${menuItem.variant!.label} / ${menuItem.variant!.quantityDesc}",
        style: f14RegularGrey,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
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
    // Auto-fill saved user details
    controller.userNameController.text = StorageService().userFullName ?? '';
    controller.userMobileController.text = StorageService().userMobile ?? '';

    Get.dialog(
      AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: AppStrings.enterYour),
                    TextSpan(
                      text: AppStrings.whatsAppNumber,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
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
                capitalizeFirstLetter: true,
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
                          // ✅ Don't call Get.back() here - placeOrder() handles dialog dismissal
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
