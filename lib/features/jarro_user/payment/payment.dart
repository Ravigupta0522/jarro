import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/payment/controller/controller.dart';
import 'package:vfoods/features/jarro_user/payment/widgets/qr_code_section.dart';

import '../../../core/helpers/exports.dart';

class PaymentScreen extends GetView<PaymentController> {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = controller.order;
    final maxWidth = Helpers.isDesktop ? 1200.0 : double.infinity;

    return Scaffold(
      appBar: Helpers.isDesktop
          ? null
          : AppBar(
              title: Text('Pay for Table ${order.tableNumber}',
                  style: f16RegularWhite),
              backgroundColor: AppColors.green,
              foregroundColor: AppColors.white,
            ),
      body: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          child: Column(
            children: [
              header(order),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: QrCodeSectionWithTimer(),
              ),
              verticalSpace20,
              upiAppsSection(), // ⬅ NEW SECTION
              verticalSpace20,
              secureFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget header(SocketUserOrderStatus order) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      width: double.infinity,
      color: AppColors.green,
      child: Column(
        children: [
          if (Helpers.isDesktop)
            Text('Pay for Table ${order.tableNumber}', style: f16RegularWhite),
          verticalSpace8,
          Text(
            '₹${(order.amount ?? 0).toStringAsFixed(2)}',
            style: f14BoldWhite.copyWith(fontSize: 40),
          ),
          verticalSpace8,
          TextButton(
            onPressed: showBill,
            child: const Text(
              AppStrings.tapToViewBill,
              style: TextStyle(
                color: AppColors.white54,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ⭐ NEW UPI APPS ICON SECTION
  Widget upiAppsSection() {
    return Column(
      children: [
        Text("Pay Using UPI Apps", style: f16BoldBlack),
        verticalSpace10,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            upiAppIcon(Assets.icons.burger.path, "PhonePe"),
            horizontalSpace20,
            upiAppIcon(Assets.icons.burger.path, "Google Pay"),
            horizontalSpace20,
            upiAppIcon(Assets.icons.burger.path, "BHIM UPI"),
          ],
        ),
        verticalSpace10,
        Obx(() {
          return controller.isProcessing.value
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: () {
                    controller.payNow("atin@ybl");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                  ),
                  child: Text("Pay Now"),
                );
        }),
      ],
    );
  }

  // SINGLE ICON WIDGET
  Widget upiAppIcon(String asset, String name) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                blurRadius: 4,
                color: Colors.black.withOpacity(0.1),
              ),
            ],
          ),
          child: Image.asset(
            asset,
            height: 40,
            width: 40,
          ),
        ),
        verticalSpace5,
        Text(name, style: f12RegularGrey),
      ],
    );
  }

  Widget secureFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock, size: 16, color: AppColors.grey),
          horizontalSpace5,
          const Text(AppStrings.secureFooter, style: f12RegularGrey),
        ],
      ),
    );
  }

  void showBill() {
    Get.dialog(
      AlertDialog(
        title: const Text("Bill Details"),
        content: const Text("Your complete bill details will be shown here."),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Close")),
        ],
      ),
    );
  }
}
