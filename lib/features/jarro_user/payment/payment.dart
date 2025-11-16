import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/payment/controller/controller.dart';
import 'package:vfoods/features/jarro_user/payment/widgets/qr_code_section.dart';
import '../../../core/helpers/exports.dart';

class PaymentScreen extends GetView<PaymentController> {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = controller.order;
    final maxWidth = Helpers.isDesktop ? 900.0 : double.infinity;

    return AppScaffold(
      isShowAppBar: false,
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _header(order),
                verticalSpace10,
                _whiteCard(
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: QrCodeSectionWithTimer(),
                  ),
                ),
                verticalSpace5,
                _upiAppsSection(),
                verticalSpace30,
                _secureFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER UI
  Widget _header(SocketUserOrderStatus order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.green,
      ),
      child: Column(
        children: [
          Text(
            "Total Amount",
            style: f16BoldWhite.copyWith(fontSize: 18),
          ),
          verticalSpace8,
          Obx(() => Text(
                "₹${controller.totalAmount.value.toStringAsFixed(2)}",
                style: f14BoldWhite.copyWith(fontSize: 42),
              )),
          verticalSpace10,
          const Text(
            "Complete your payment to confirm the order",
            style: f12RegularWhite,
          ),
        ],
      ),
    );
  }

  // MAIN WHITE CARD WRAPPER
  Widget _whiteCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  // UPI LIST UI
  Widget _upiAppsSection() {
    return Column(
      children: [
        verticalSpace15,
        _whiteCard(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Column(
              children: [
                const Text("Pay using UPI Apps", style: f16BoldBlack),
                verticalSpace10,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _upiAppIcon(Assets.icons.phonePay.path, "PhonePe"),
                    _upiAppIcon(Assets.icons.goglepay.path, "GPay"),
                    _upiAppIcon(Assets.icons.paytm.path, "Paytm"),
                    _upiAppIcon(Assets.icons.bhim.path, "BHIM"),
                  ],
                ),
                verticalSpace5
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ICON TILE
  Widget _upiAppIcon(String asset, String name) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.08),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Image.asset(asset, height: 38, width: 38),
        ),
        verticalSpace5,
        Text(name, style: f12RegularGrey),
      ],
    );
  }

  Widget _secureFooter() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock, size: 16, color: AppColors.grey),
        horizontalSpace5,
        const Text(
          AppStrings.secureFooter,
          style: f12RegularGrey,
        ),
      ],
    );
  }
}
