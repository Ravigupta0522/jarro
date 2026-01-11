import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class CreateInvoiceButton extends GetView<AdminInvoiceController> {
  const CreateInvoiceButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ElevatedButton.icon(
        onPressed: controller.loading.value
            ? null
            : () => controller.handleCreateInvoice(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
        ),
        icon: controller.loading.value
            ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.receipt_long_rounded, size: 18),
        label: Text(
          controller.loading.value ? 'Creating...' : AppStrings.createInvoice,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
