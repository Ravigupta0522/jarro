import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';

class MyCartScreen extends GetView<UserOrderController> {
  const MyCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: UserAppBarWithDrawer(
        showBackButton: true,
        title: AppStrings.myCart.tr,
      ),
      body: cartBody(context),
      bottomNavigationBar: bottomSummary(),
    );
  }

  Widget cartBody(BuildContext context) {
    return Obx(() {
      if (controller.menuCartList.isEmpty) {
        return emptyCart();
      }

      return SingleChildScrollView(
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
          Text(
            AppStrings.yourBasketEmpty.tr,
            style: f16BoldGrey,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: Get.back,
            child: Text(
              AppStrings.addSomeItems.tr,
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
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final menuItem = controller.menuCartList[index];
        String? imageUrl =
            (menuItem.imageUrls != null && menuItem.imageUrls!.isNotEmpty)
                ? menuItem.imageUrls!.first
                : null;
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          Assets.icons.pizza.path,
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(width: 8),
                // Content - Flexible to prevent overflow
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Name
                      Text(
                        menuItem.name?.capitalizeFirstLetter() ?? '',
                        style: f14BoldBlack,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Price and Variant - Wrap if needed
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "${AppStrings.rupeeSymbol.tr}${menuItem.price.toStringAsFixed(2)}",
                            style:
                                f14BoldBlack.copyWith(color: AppColors.green),
                          ),
                          if (menuItem.variant != null)
                            _buildVariantSection(menuItem),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Counter and Total - Fixed width
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 65,
                      height: 32,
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
                    const SizedBox(height: 4),
                    Text(
                      "${AppStrings.total.tr}: ${AppStrings.rupeeSymbol.tr}${(menuItem.price * menuItem.quantity).toStringAsFixed(2)}",
                      style: f12BoldBlack,
                    ),
                  ],
                ),
              ],
            ),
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
          "${AppStrings.rupeeSymbol.tr}${((menuItem.price) * (menuItem.quantity)).toStringAsFixed(2)}",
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
      return GestureDetector(
        onTap: () => controller.openVariantSheetForCartItem(menuItem),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.grey.withOpacity(0.08),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: AppColors.grey.withOpacity(0.25),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${menuItem.variant!.label?.capitalizeFirstLetter()} / ${menuItem.variant!.quantityDesc?.capitalizeFirstLetter()}",
                style: f12RegularGrey.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(width: 3),
              Icon(
                Icons.edit_outlined,
                size: 11,
                color: AppColors.grey.withOpacity(0.7),
              ),
            ],
          ),
        ),
      );
    } else {
      return Text(
        "${menuItem.variant!.label?.capitalizeFirstLetter()} / ${menuItem.variant!.quantityDesc?.capitalizeFirstLetter()}",
        style: f12RegularGrey,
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
          Text(AppStrings.addMoreItems.tr,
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
              label: AppStrings.addNote.tr,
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
              Text(AppStrings.noteForRestaurant.tr,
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
      final subtotal = controller.menuCartList.fold<double>(0, (sum, item) {
        return sum + (item.price * item.quantity);
      });

      final charges = controller.paymentSettings.value?.charges ?? [];

      final tableCharge =
          controller.qrInfoResponse.value?.table?.pricePerHour ?? 0.0;

      double totalCharges = 0.0;
      List<Widget> chargeWidgets = [];

      for (var charge in charges) {
        if (charge.isActive == true) {
          double chargeAmount = 0.0;

          if (charge.type == 'percentage') {
            chargeAmount = subtotal * (charge.value?.toDouble() ?? 0) / 100;
          } else if (charge.type == 'fixed' || charge.type == 'amount') {
            chargeAmount = charge.value?.toDouble() ?? 0;
          }

          totalCharges += chargeAmount;
          chargeWidgets.add(_buildChargeRow(
            charge.name ?? AppStrings.charge.tr,
            chargeAmount,
            isPercentage: charge.type == 'percentage',
            percentValue: charge.value?.toDouble(),
          ));
          chargeWidgets.add(verticalSpace5);
        }
      }

      if (tableCharge > 0) {
        totalCharges += tableCharge;
        chargeWidgets.add(_buildChargeRow(AppStrings.tableCharge.tr, tableCharge));
        chargeWidgets.add(verticalSpace5);
      }

      final totalPrice = subtotal + totalCharges;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.itemTotal.tr, style: f14BoldBlack),
                Text("${AppStrings.rupeeSymbol.tr}${subtotal.toStringAsFixed(2)}",
                    style: f14BoldBlack),
              ],
            ),
            if (chargeWidgets.isNotEmpty) ...[
              verticalSpace5,
              ...chargeWidgets,
            ],
            const Divider(height: 20, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.toPay.tr,
                      style: f16BoldBlack,
                    ),
                    horizontalSpace5,
                    Text(
                      "${AppStrings.rupeeSymbol.tr}${totalPrice.toStringAsFixed(1)}",
                      style: f16BoldBlack.copyWith(color: AppColors.green),
                    ),
                  ],
                ),
                _placeOrderButton(),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildChargeRow(
    String label,
    double amount, {
    bool isPercentage = false,
    double? percentValue,
  }) {
    String displayLabel = label;
    if (isPercentage && percentValue != null) {
      displayLabel = "$label (${percentValue.toStringAsFixed(1)}%)";
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(displayLabel, style: f14RegularGrey),
        Text(
          "${AppStrings.rupeeSymbol.tr}${amount.toStringAsFixed(2)}",
          style: f14RegularGrey,
        ),
      ],
    );
  }

  Widget _placeOrderButton() {
    return RoundedButton(
      onPressed: () {
        if (controller.menuCartList.isEmpty) {
          Helpers.showSnackBar(AppStrings.yourBasketEmpty.tr);
          return;
        }

        // Auto-fill from storage
        controller.userNameController.text =
            StorageService().userFullName ?? '';
        controller.userMobileController.text =
            StorageService().userMobile ?? '';

        final hasUserDetails =
            controller.userMobileController.text.isNotEmpty &&
                controller.userNameController.text.isNotEmpty;

        // If parent order ID exists or we have user details, try to skip dialog
        if (controller.parentOrderId.value != null || hasUserDetails) {
          // Validate that we have the required details
          if (controller.userNameController.text.isEmpty ||
              controller.userMobileController.text.isEmpty) {
            // If details are missing, show dialog
            showUserDetailsDialog();
          } else {
            // Directly place order without showing dialog
            controller.placeOrder();
          }
        } else {
          // First order - show dialog
          showUserDetailsDialog();
        }
      },
      text: AppStrings.placeOrder.tr,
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
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: AppStrings.enterYour.tr),
                    TextSpan(
                      text: AppStrings.whatsAppNumber.tr,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
                    ),
                    TextSpan(text: AppStrings.toReceiveBill.tr),
                    TextSpan(text: AppStrings.whatsAppNumberHint.tr),
                  ],
                ),
                textAlign: TextAlign.center,
                style: f14RegularGrey,
              ),
              verticalSpace20,
              AppTextField(
                textEditingController: controller.userNameController,
                hintText: AppStrings.name.tr,
                titleText: AppStrings.name.tr,
                textCapitalization: TextCapitalization.words,
                capitalizeFirstLetter: true,
              ),
              verticalSpace20,
              AppTextField(
                textEditingController: controller.userMobileController,
                hintText: AppStrings.whatsAppNumber.tr,
                titleText: AppStrings.whatsAppNumber.tr,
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
                        text: AppStrings.confirm.tr,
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
            Text(AppStrings.addInstructions.tr, style: f18BoldBlack),
            verticalSpace10,
            AppTextField(
              textEditingController: controller.instructionCntr,
              hintText: AppStrings.writeInstructions.tr,
              titleText: AppStrings.instructions.tr,
              maxLines: 5,
            ),
            verticalSpace20,
            Row(
              children: [
                Expanded(
                  child: OutlinedPrimaryButton(
                    borderColor: AppColors.green,
                    text: AppStrings.clear.tr,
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
                    text: AppStrings.save.tr,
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
