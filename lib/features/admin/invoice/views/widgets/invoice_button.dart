import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class CreateInvoiceButton extends GetView<AdminInvoiceController> {
  const CreateInvoiceButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.loading.value;
      final hasInvoice = controller.hasInvoice.value;

      return HoverWidget(
        onTap: isLoading
            ? null
            : () => hasInvoice
                ? controller.viewExistingInvoice()
                : controller.handleCreateInvoice(),
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: isHovered && !isLoading
                ? (Matrix4.identity()..scale(1.05))
                : Matrix4.identity(),
            decoration: BoxDecoration(
              color: hasInvoice ? AppColors.successGreen : AppColors.primary,
              borderRadius: BorderRadius.circular(8),
              boxShadow: isHovered && !isLoading
                  ? [
                      BoxShadow(
                        color: (hasInvoice
                                ? AppColors.successGreen
                                : AppColors.primary)
                            .withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [
                      const BoxShadow(
                        color: Colors.black12,
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      )
                    ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading) ...[
                  const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ] else ...[
                  Icon(
                      hasInvoice
                          ? Icons.visibility_outlined
                          : Icons.receipt_long_rounded,
                      size: 18,
                      color: Colors.white),
                ],
                const SizedBox(width: 8),
                Text(
                  isLoading
                      ? 'Creating...'
                      : hasInvoice
                          ? 'Invoice Preview'
                          : AppStrings.createInvoice,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
