import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/jarro_home.dart';

class PaymentStatusDialog {
  static void show({
    required String status,
    required String message,
    String? rejectionReason,
  }) {
    if (Get.context == null) return;

    final bool isVerified = status.toLowerCase() == 'verified';

    Get.dialog(
      Dialog(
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
                isVerified ? 'Payment Verified! 🎉' : 'Payment Rejected',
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
                  'Reason: $rejectionReason',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              // Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.offAll(() => const JarroHomeScreen(),
                        binding:
                            BindingsBuilder.put(() => UserOrderController()));
                    Get.back();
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
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
