import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_action_buttons.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_receipt_preview.dart';

class AdminInvoicePreviewScreen extends GetView<AdminInvoiceController> {
  final CreateInvoicesResponse invoiceResponse;
  const AdminInvoicePreviewScreen({super.key, required this.invoiceResponse});

  // GlobalKey for capturing the invoice widget as image
  static final GlobalKey _invoiceKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          // Main Content
          Expanded(
            child: _buildPreviewContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isDesktop = width > 900;
    final invoice = invoiceResponse.invoice;

    if (isDesktop) {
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
                const Text(
                  'Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                InvoiceVerticalActionButton(
                  icon: Icons.print,
                  label: 'Print Invoice',
                  color: AppColors.primary,
                  onPressed: () => controller.printInvoice(invoice),
                ),
                // Share button hidden on desktop
                if (!Helpers.isDesktop) ...[
                  const SizedBox(height: 12),
                  InvoiceVerticalActionButton(
                    icon: Icons.share,
                    label: 'Share',
                    color: AppColors.green,
                    onPressed: () => controller.shareInvoice(invoice),
                  ),
                ],
                if (Helpers.isDesktop) const SizedBox(height: 12),
                InvoiceVerticalActionButton(
                  icon: Icons.download,
                  label: 'Download',
                  color: Colors.blue,
                  onPressed: () => controller.downloadInvoice(invoice),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  if (controller.isWhatsAppCooldown.value) {
                    return const SizedBox.shrink();
                  }
                  return InvoiceVerticalActionButton(
                    icon: Icons.chat,
                    label: 'Send via WhatsApp',
                    color: const Color(0xFF25D366), // WhatsApp green color
                    onPressed: () => controller.sendInvoiceViaWhatsApp(
                      invoice,
                      _invoiceKey,
                    ),
                  );
                }),
              ],
            ),
          ),

          // Right side: Receipt preview (Flutter Widget)
          Expanded(
            child: Center(
              child: Container(
                width: 320,
                height: height - 120,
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
                  child: RepaintBoundary(
                    key: _invoiceKey,
                    child: InvoiceReceiptPreview(invoice: invoice),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Mobile/Tablet: Compact layout
    return Column(
      children: [
        // Compact action buttons for mobile
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              InvoiceCompactActionButton(
                icon: Icons.print,
                label: 'Print',
                onPressed: () => controller.printInvoice(invoice),
              ),
              // Mobile: Show Share button | Desktop: Show Download button
              InvoiceCompactActionButton(
                icon: Helpers.isMobile ? Icons.share : Icons.download,
                label: Helpers.isMobile ? 'Share' : 'Download',
                onPressed: () => Helpers.isMobile
                    ? controller.shareInvoice(invoice)
                    : controller.downloadInvoice(invoice),
              ),
              // WhatsApp Share button
              Obx(() {
                if (controller.isWhatsAppCooldown.value) {
                  return const SizedBox.shrink();
                }
                return InvoiceCompactActionButton(
                  icon: Icons.chat,
                  label: 'WhatsApp',
                  onPressed: () => controller.sendInvoiceViaWhatsApp(
                    invoice,
                    _invoiceKey,
                  ),
                );
              }),
            ],
          ),
        ),

        // Flutter Widget Preview - fits in remaining space
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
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
              child: RepaintBoundary(
                key: _invoiceKey,
                child: InvoiceReceiptPreview(invoice: invoice),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
