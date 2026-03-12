import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_preview_controller.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_action_buttons.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_preview_widget.dart';

class InvoiceMobileLayout extends GetView<UserInvoicePreviewController> {
  final invoice_model.Data invoice;

  const InvoiceMobileLayout({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final isMobile = Helpers.isMobile;

    return Column(
      children: [
        // Compact action buttons for mobile
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 16,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              InvoiceCompactActionButton(
                icon: Icons.print,
                label: AppStrings.print.tr,
                onPressed: controller.onPrint,
              ),
              // Mobile: Show Share button | Desktop: Show Download button
              InvoiceCompactActionButton(
                icon: isMobile ? Icons.share : Icons.download,
                label: isMobile ? AppStrings.share.tr : AppStrings.download.tr,
                onPressed:
                    isMobile ? controller.onShare : controller.onDownload,
              ),
            ],
          ),
        ),

        // Flutter Widget Preview - fits in remaining space
        Expanded(
          child: Container(
            margin: EdgeInsets.fromLTRB(
              isMobile ? 12 : 16,
              0,
              isMobile ? 12 : 16,
              isMobile ? 12 : 16,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: InvoicePreviewWidget(invoice: invoice),
            ),
          ),
        ),
      ],
    );
  }
}
