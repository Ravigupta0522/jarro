import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/jarro_home.dart';
import 'package:vfoods/features/jarro_user/user_invoice/user_invoice_preview_screen.dart';

class PaymentStatusDialog {
  static void show({
    required String status,
    required String message,
    String? rejectionReason,
    String? invoiceId,
  }) {
    if (Get.context == null) return;

    // Clear payment pending status from storage
    final storage = GetStorage();
    storage.remove('payment_verification_status');

    final bool isVerified = status.toLowerCase() == 'verified';

    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isVerified
                    ? [
                        const Color(0xFF11998e),
                        const Color(0xFF38ef7d)
                      ] // Greenish for success
                    : [
                        const Color(0xFFcb2d3e),
                        const Color(0xFFef473a)
                      ], // Reddish for rejection
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isVerified
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 48,
                    color: isVerified
                        ? const Color(0xFF11998e)
                        : const Color(0xFFcb2d3e),
                  ),
                ),
                const SizedBox(height: 20),
                // Title
                Text(
                  isVerified
                      ? AppStrings.paymentVerifiedEmoji.tr
                      : AppStrings.paymentRejected.tr,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Message
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (!isVerified &&
                    rejectionReason != null &&
                    rejectionReason.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${AppStrings.reason.tr}$rejectionReason',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                // Buttons
                if (isVerified && invoiceId != null) ...[
                  // View Invoice Button for verified payment
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Get.back(); // Close payment dialog

                        // Show single loading dialog
                        Get.dialog(
                          PopScope(
                            canPop: false,
                            child: Container(
                              color: Colors.black54,
                              child: Center(
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CircularProgressIndicator(),
                                        const SizedBox(height: 16),
                                        Text(AppStrings.loadingInvoice.tr),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          barrierDismissible: false,
                        );

                        try {
                          // Fetch invoice details
                          final apiService = DioClient().apiService;
                          final response = await apiService
                              .getUserInvoicesDetails(invoiceId);

                          // Wait for PDF generation to complete (covers API + PDF time)
                          await Future.delayed(
                              const Duration(milliseconds: 1000));

                          // Close loading dialog
                          Get.back();

                          // Navigate directly to invoice preview
                          // The preview screen will handle PDF generation
                          Get.to(
                            () => UserInvoicePreviewScreen(
                              invoiceResponse: response,
                            ),
                          );
                        } catch (e) {
                          // Close loading dialog
                          Get.back();

                          Helpers.showSnackBar(
                              '${AppStrings.failedToLoadInvoice.tr}$e');

                          // Navigate to home on error
                          Get.offAll(
                            () => const JarroHomeScreen(),
                            binding: BindingsBuilder.put(
                                () => UserOrderController()),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF11998e),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.receipt_long),
                      label: Text(
                        AppStrings.viewInvoice.tr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Close Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back(); // Close dialog
                        Get.offAll(
                          () => const JarroHomeScreen(),
                          binding:
                              BindingsBuilder.put(() => UserOrderController()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        AppStrings.close.tr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // OK Button for rejected or verified without invoice
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back(); // Close dialog
                        Get.offAll(
                          () => const JarroHomeScreen(),
                          binding:
                              BindingsBuilder.put(() => UserOrderController()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: isVerified
                            ? const Color(0xFF11998e)
                            : const Color(0xFFcb2d3e),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        AppStrings.ok.tr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
