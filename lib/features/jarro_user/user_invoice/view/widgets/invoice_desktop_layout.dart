import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_preview_controller.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_action_buttons.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_preview_widget.dart';

class InvoiceDesktopLayout extends GetView<UserInvoicePreviewController> {
  final invoice_model.Data invoice;

  const InvoiceDesktopLayout({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    // Desktop: Show receipt-like compact view
    return Row(
      children: [
        // Left side: Action buttons
        Container(
          width: 200,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.actions.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              InvoiceVerticalActionButton(
                icon: Icons.print,
                label: AppStrings.printInvoice.tr,
                color: AppColors.primary,
                onPressed: controller.onPrint,
              ),
              const SizedBox(height: 12),
              InvoiceVerticalActionButton(
                icon: Icons.share,
                label: AppStrings.share.tr,
                color: AppColors.green,
                onPressed: controller.onShare,
              ),
              const SizedBox(height: 12),
              InvoiceVerticalActionButton(
                icon: Icons.download,
                label: AppStrings.download.tr,
                color: Colors.blue,
                onPressed: controller.onDownload,
              ),
            ],
          ),
        ),

        // Right side: Receipt preview (Flutter Widget)
        Expanded(
          child: Center(
            child: Container(
              width: 320,
              height: MediaQuery.of(context).size.height - 120,
              margin: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: InvoicePreviewWidget(invoice: invoice),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
