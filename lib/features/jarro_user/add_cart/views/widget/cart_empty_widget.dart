import 'package:vfoods/core/helpers/exports.dart';

class CartEmptyWidget extends StatelessWidget {
  const CartEmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(Assets.lottie.emptyCart.path,
              width: 100, height: 100, repeat: true),
          const SizedBox(height: 16),
          const Text(AppStrings.yourBasketEmpty, style: f16BoldGrey),
          const SizedBox(height: 8),
          TextButton(
            onPressed: Get.back,
            child: const Text(AppStrings.addSomeItems,
                style: f14RegularPrimary, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
