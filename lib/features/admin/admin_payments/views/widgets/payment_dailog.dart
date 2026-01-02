import '../../../../../core/helpers/exports.dart';
import '../../../../../core/models/response_model/payments/get_payment_res.dart';
import '../../controller/payments_controller.dart';

class ProcessPaymentDialog extends StatefulWidget {
  final PaymentSubmission payment;
  final AdminPaymentsController controller;

  const ProcessPaymentDialog({
    super.key,
    required this.payment,
    required this.controller,
  });

  @override
  State<ProcessPaymentDialog> createState() => _ProcessPaymentDialogState();
}

class _ProcessPaymentDialogState extends State<ProcessPaymentDialog> {
  bool isRejecting = false;
  final TextEditingController reasonController = TextEditingController();

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: Get.width > 600 ? 500 : Get.width * 0.9,
          maxHeight: Get.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Payment Details",
                    style: f18BoldBlack,
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Content
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Screenshot
                    if (widget.payment.screenshotUrl != null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 400),
                            child: Image.network(
                              widget.payment.screenshotUrl!,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const SizedBox(
                                  height: 200,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  height: 200,
                                  child: Center(
                                    child: Text('Failed to load image'),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                    // Info Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow("Customer",
                              "${widget.payment.user?.name} (${widget.payment.user?.mobile})"),
                          verticalSpace10,
                          _buildInfoRow("Amount",
                              "${AppStrings.rupee}${widget.payment.amount}"),
                          verticalSpace10,
                          if (widget.payment.comments != null &&
                              widget.payment.comments!.isNotEmpty) ...[
                            const Text(
                              "Comments",
                              style: f14SemiboldBlack,
                            ),
                            verticalSpace4,
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.grey100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.grey200),
                              ),
                              child: Text(
                                widget.payment.comments!,
                                style: f14RegularGrey,
                              ),
                            ),
                            verticalSpace20,
                          ],
                        ],
                      ),
                    ),

                    // Rejection Input (if active)
                    if (isRejecting)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Rejection Reason", style: f14BoldRed),
                            verticalSpace10,
                            AppTextField(
                              textEditingController: reasonController,
                              hintText: "Enter reason...",
                              maxLines: 3,
                              isRequired: true,
                              autoFocus: true,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1),

            // Actions Footer
            if (widget.payment.status == 'pending_verification')
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!isRejecting) ...[
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            isRejecting = true;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.red,
                          side: const BorderSide(color: AppColors.red),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        icon: const Icon(Icons.close),
                        label: const Text("Reject"),
                      ),
                      horizontalSpace10,
                      ElevatedButton.icon(
                        onPressed: () {
                          if (widget.payment.id != null) {
                            Get.back();
                            widget.controller
                                .approvePayment(widget.payment.id!);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        icon: const Icon(Icons.check),
                        label: const Text("Approve Payment"),
                      ),
                    ] else ...[
                      TextButton(
                        onPressed: () {
                          setState(() {
                            isRejecting = false;
                            reasonController.clear();
                          });
                        },
                        child: const Text("Cancel Rejection"),
                      ),
                      horizontalSpace10,
                      ElevatedButton(
                        onPressed: () {
                          if (reasonController.text.trim().isNotEmpty &&
                              widget.payment.id != null) {
                            Get.back();
                            widget.controller.rejectPayment(widget.payment.id!,
                                reasonController.text.trim());
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Confirm Reject"),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          "$label: ",
          style: f14RegularGrey,
        ),
        Text(
          value,
          style: f14SemiboldBlack,
        ),
      ],
    );
  }
}
