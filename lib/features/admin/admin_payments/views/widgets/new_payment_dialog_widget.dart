import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';

class NewPaymentDialogWidget extends StatefulWidget {
  const NewPaymentDialogWidget({super.key, required this.payment});
  final PaymentSubmission payment;

  @override
  State<NewPaymentDialogWidget> createState() => _NewPaymentDialogWidgetState();
}

class _NewPaymentDialogWidgetState extends State<NewPaymentDialogWidget> {
  final TextEditingController _rejectionReasonController =
      TextEditingController();

  @override
  void dispose() {
    _rejectionReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: 400,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: Helpers.height * 0.8, // dialog max 80% height
            ),
            child: Column(
              children: [
                // ❌ Close Button
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                // 🔼 Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // 💳 Payment Icon
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(
                            Icons.payment,
                            size: 40,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // 📝 Title
                        Text(
                          AppStrings.newPaymentSubmission.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 👤 User Details
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildInfoRow(
                                AppStrings.customer.tr,
                                widget.payment.user?.name ?? AppStrings.unknown.tr,
                                Icons.person,
                              ),
                              const Divider(height: 16),
                              _buildInfoRow(
                                AppStrings.mobile.tr,
                                widget.payment.user?.mobile ??
                                    AppStrings.notAvailable.tr,
                                Icons.phone,
                              ),
                              const Divider(height: 16),
                              _buildInfoRow(
                                AppStrings.table.tr,
                                widget.payment.tableId?.tableNumber ??
                                    AppStrings.notAvailable.tr,
                                Icons.table_restaurant,
                              ),
                              const Divider(height: 16),
                              _buildInfoRow(
                                AppStrings.amount.tr,
                                "₹${widget.payment.amount ?? 0}",
                                Icons.currency_rupee,
                                valueColor: AppColors.green,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),

                        // 📸 Payment Screenshot
                        if (widget.payment.screenshotUrl != null &&
                            widget.payment.screenshotUrl!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.paymentScreenshot.tr,
                                style: f16BoldBlack,
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(12)),
                                child: Image.network(
                                  widget.payment.screenshotUrl!,
                                  fit: BoxFit.fitWidth,
                                  width: double.infinity,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      height: 250,
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    height: 250,
                                    color: Colors.grey.shade200,
                                    child: const Center(
                                      child: Icon(
                                        Icons.error_outline,
                                        size: 50,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 15),
                            ],
                          ),

                        // 💬 Comments Section
                        if (widget.payment.comments != null &&
                            widget.payment.comments!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.comments.tr,
                                style: f16BoldBlack,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(12)),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(
                                  widget.payment.comments!,
                                  style: f14RegularBlack,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),

                verticalSpace15,

                // 🔽 Fixed Buttons at Bottom
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        backgroundColor: AppColors.green,
                        onPressed: () async {
                          // Close dialog first
                          Get.back();
                          // Then approve payment and navigate to invoice
                          await Get.find<AdminPaymentsController>()
                              .approvePayment(widget.payment);
                        },
                        text: AppStrings.accept.tr,
                      ),
                    ),
                    horizontalSpace10,
                    Expanded(
                      flex: 1,
                      child: PrimaryButton(
                        backgroundColor: AppColors.red,
                        onPressed: () {
                          _showRejectionDialog();
                        },
                        text: AppStrings.reject.tr,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: f14RegularGrey,
        ),
        Expanded(
          child: Text(
            value,
            style: f14BoldBlack.copyWith(
              color: valueColor ?? Colors.black,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  void _showRejectionDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: 350,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.rejectPayment.tr,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  AppStrings.pleaseProvideReasonForRejection.tr,
                  style: f14RegularGrey,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _rejectionReasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: AppStrings.enterRejectionReason.tr,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(AppStrings.cancel.tr),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        backgroundColor: AppColors.red,
                        onPressed: () {
                          if (_rejectionReasonController.text.trim().isEmpty) {
                            Helpers.showSnackBar(
                                AppStrings.pleaseProvideRejectionReason.tr);
                            return;
                          }
                          Get.back(); // Close rejection dialog
                          Get.back(); // Close payment dialog
                          Get.find<AdminPaymentsController>().rejectPayment(
                            widget.payment.id!,
                            _rejectionReasonController.text.trim(),
                          );
                        },
                        text: AppStrings.reject.tr,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
