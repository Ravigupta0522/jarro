import 'package:vfoods/features/jarro_user/payment/controller/payment_controller.dart';
import '../../../core/helpers/exports.dart';
import 'widgets/payment_info_expansion_card.dart';
import 'widgets/qr_code_section_with_timer.dart';

class PaymentScreen extends GetView<PaymentController> {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double maxWidth = Helpers.isDesktop ? 1200 : double.infinity;

    return Scaffold(
      appBar: Helpers.isDesktop
          ? null
          : AppBar(
              title: _buildAppBarTitle(),
              centerTitle: true,
              backgroundColor: AppColors.green,
              foregroundColor: AppColors.white,
            ),
      body: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(),
              _buildSectionTitle('Quick Pay Options'),

              // ✅ View QR Button
              qrCodeButton(),

              // ✅ Show QR when toggled
              Obx(() => controller.showQr.value
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: QrCodeSectionWithTimer(),
                    )
                  : const SizedBox.shrink()),

              verticalSpace20,

              // ✅ Installed UPI Apps Section
              _buildSectionTitle('Pay with Installed UPI Apps'),
              // _buildUpiAppsList(),

              verticalSpace20,

              // ✅ UPI ID Section
              _buildUpiSection(),

              verticalSpace10,

              // ✅ Bank Details Section
              // _buildBankDetailsSection(),
              verticalSpace20,
              _buildSecureFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Padding qrCodeButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Obx(() => ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.qr_code),
            label: Text(controller.showQr.value ? 'Hide QR' : 'View QR'),
            onPressed: controller.toggleQrVisibility,
          )),
    );
  }

  /// AppBar Title
  Widget _buildAppBarTitle() {
    return Text(
      'Pay for ${controller.restaurantName} - ${controller.tableNumber}',
      style: f16RegularWhite,
    );
  }

  /// Header Section
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      color: AppColors.green,
      width: double.infinity,
      child: Column(
        children: [
          if (Helpers.isDesktop) _buildAppBarTitle(),
          if (Helpers.isDesktop) verticalSpace8,
          _buildAmountText(),
          verticalSpace8,
          _buildBillButton(),
        ],
      ),
    );
  }

  /// Amount Text
  Widget _buildAmountText() {
    return Text(
      '₹${controller.totalAmount.toStringAsFixed(2)}',
      style: f14BoldWhite.copyWith(fontSize: 40),
    );
  }

  /// Bill Details Button
  Widget _buildBillButton() {
    return TextButton(
      onPressed: () {},
      child: const Text(
        'Tap to view detailed bill',
        style: TextStyle(
          color: AppColors.white54,
          fontSize: 14,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.white54,
        ),
      ),
    );
  }

  /// Section Title
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(title, style: f18BoldBlack),
    );
  }

  /// Installed UPI Apps
  // Widget _buildUpiAppsList() {
  //   return FutureBuilder<List<UpiApp>>(
  //     future: controller.appsFuture,
  //     builder: (context, snapshot) {
  //       if (snapshot.connectionState != ConnectionState.done) {
  //         return const Center(child: CircularProgressIndicator());
  //       }
  //       if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
  //         return const Center(child: Text("No UPI apps found"));
  //       }

  //       return Wrap(
  //         spacing: 12,
  //         runSpacing: 12,
  //         alignment: WrapAlignment.center,
  //         children: snapshot.data!.map((app) {
  //           return InkWell(
  //             onTap: () => controller.initiateUpiPayment(app),
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Image.memory(
  //                   app.icon,
  //                   width: 60,
  //                   height: 60,
  //                 ),
  //                 const SizedBox(height: 6),
  //                 Text(
  //                   app.name,
  //                   style: const TextStyle(fontSize: 12),
  //                 ),
  //               ],
  //             ),
  //           );
  //         }).toList(),
  //       );
  //     },
  //   );
  // }

  /// UPI Section
  Widget _buildUpiSection() {
    return PaymentInfoExpansionCard(
      icon: Icons.payments,
      title: 'Pay by UPI ID',
      titleStyle: f14BoldBlack60,
      children: [
        verticalSpace10,
        _buildCopyRow('atin8874@okaxis'),
        verticalSpace10,
        _buildCopyRow('atin8874@oksbi'),
        verticalSpace10,
        _buildCopyRow('atin8874@okhdfc'),
      ],
    );
  }

  Widget _buildCopyRow(String value) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(value, style: f16RegularBlack),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 18),
          tooltip: 'Copy',
          onPressed: () {
            Get.snackbar('Copied', value, snackPosition: SnackPosition.BOTTOM);
            Helpers.copyToClipboard(value);
          },
        ),
      ],
    );
  }

  /// Bank Details Section
  Widget _buildBankDetailsSection() {
    return PaymentInfoExpansionCard(
      icon: Icons.account_balance,
      title: 'Bank Details',
      titleStyle: f14BoldBlack60,
      children: [
        verticalSpace10,
        _buildCopyRow('Bank: Union Bank of India'),
        verticalSpace10,
        _buildCopyRow('A/C No: 1234567890'),
        verticalSpace10,
        _buildCopyRow('IFSC: HDFC0001234'),
      ],
    );
  }

  /// Secure Footer
  Widget _buildSecureFooter() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, size: 16, color: AppColors.grey),
            horizontalSpace5,
            const Text(
              'Secure payment powered by Jarro',
              style: f12RegularGrey,
            ),
          ],
        ),
      ),
    );
  }
}
