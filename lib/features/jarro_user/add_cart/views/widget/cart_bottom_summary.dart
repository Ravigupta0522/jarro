import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartBottomSummary extends StatelessWidget {
  final UserOrderController controller;
  const CartBottomSummary({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final subtotal = controller.menuCartList
          .fold<double>(0, (sum, item) => sum + item.price * item.quantity);
      final charges = controller.paymentSettings.value?.charges ?? [];
      final tableCharge =
          controller.qrInfoResponse.value?.table?.pricePerHour ?? 0.0;

      double totalCharges = 0.0;
      List<Widget> chargeWidgets = [];

      for (var charge in charges) {
        if (charge.isActive == true) {
          final double amount = charge.type == 'percentage'
              ? subtotal * (charge.value?.toDouble() ?? 0) / 100
              : charge.value?.toDouble() ?? 0;
          totalCharges += amount;
          chargeWidgets.add(CartChargeRow(
            label: charge.name ?? AppStrings.charge,
            amount: amount,
            isPercentage: charge.type == 'percentage',
            percentValue: charge.value?.toDouble(),
          ));
          chargeWidgets.add(verticalSpace5);
        }
      }

      if (tableCharge > 0) {
        totalCharges += tableCharge;
        chargeWidgets.add(
            CartChargeRow(label: AppStrings.tableCharge, amount: tableCharge));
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
                const Text(AppStrings.itemTotal, style: f14BoldBlack),
                Text("${AppStrings.rupeeSymbol}${subtotal.toStringAsFixed(2)}",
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
                    const Text(AppStrings.toPay, style: f16BoldBlack),
                    horizontalSpace5,
                    Text(
                      "${AppStrings.rupeeSymbol}${totalPrice.toStringAsFixed(1)}",
                      style: f16BoldBlack.copyWith(color: AppColors.green),
                    ),
                  ],
                ),
                CartPlaceOrderButton(controller: controller),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class CartChargeRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isPercentage;
  final double? percentValue;

  const CartChargeRow({
    super.key,
    required this.label,
    required this.amount,
    this.isPercentage = false,
    this.percentValue,
  });

  @override
  Widget build(BuildContext context) {
    final displayLabel = (isPercentage && percentValue != null)
        ? "$label (${percentValue!.toStringAsFixed(1)}%)"
        : label;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(displayLabel, style: f14RegularGrey),
        Text("${AppStrings.rupeeSymbol}${amount.toStringAsFixed(2)}",
            style: f14RegularGrey),
      ],
    );
  }
}

class CartPlaceOrderButton extends StatelessWidget {
  final UserOrderController controller;
  const CartPlaceOrderButton({super.key, required this.controller});

  void _onPressed() {
    if (controller.menuCartList.isEmpty) {
      Helpers.showSnackBar(AppStrings.yourBasketEmpty);
      return;
    }

    controller.userNameController.text = StorageService().userFullName ?? '';
    controller.userMobileController.text = StorageService().userMobile ?? '';

    final hasDetails = controller.userMobileController.text.isNotEmpty &&
        controller.userNameController.text.isNotEmpty;

    if (controller.parentOrderId.value != null || hasDetails) {
      if (controller.userNameController.text.isEmpty ||
          controller.userMobileController.text.isEmpty) {
        _showUserDetailsDialog();
      } else {
        controller.placeOrder();
      }
    } else {
      _showUserDetailsDialog();
    }
  }

  void _showUserDetailsDialog() {
    controller.userNameController.text = StorageService().userFullName ?? '';
    controller.userMobileController.text = StorageService().userMobile ?? '';

    Get.dialog(
      AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text.rich(
                TextSpan(children: [
                  TextSpan(text: AppStrings.enterYour),
                  TextSpan(
                    text: AppStrings.whatsAppNumber,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  TextSpan(text: AppStrings.toReceiveBill),
                  TextSpan(text: AppStrings.whatsAppNumberHint),
                ]),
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
                            controller.userMobileController.text.trim(),
                          ]);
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

  @override
  Widget build(BuildContext context) {
    return RoundedButton(
      onPressed: _onPressed,
      text: AppStrings.placeOrder,
      buttonTextStyle: f14BoldWhite,
      width: 180,
      height: 50,
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.white,
      rightIcon: Icons.arrow_forward_ios_outlined,
    );
  }
}
