import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class AdminInvoicePreviewScreen extends GetView<AdminInvoiceController> {
  final CreateInvoicesResponse invoiceResponse;
  const AdminInvoicePreviewScreen({super.key, required this.invoiceResponse});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          // Main Content
          Expanded(
            child: FutureBuilder<Uint8List>(
              future: _generatePdf(invoiceResponse.invoice),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('❌ PDF Generation Error: ${snapshot.error}');
                  return _buildErrorState(snapshot.error.toString());
                }

                if (!snapshot.hasData) {
                  return _buildLoadingState();
                }

                return _buildPreviewContent(context, snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> _generatePdf(Invoice? invoice) async {
    final pdf = pw.Document();
    if (invoice == null) return pdf.save();

    // Debug: Check applied charges
    debugPrint(
        '🔍 Applied Charges Count: ${invoice.charges?.appliedCharges?.length ?? 0}');
    if (invoice.charges?.appliedCharges != null) {
      for (var charge in invoice.charges!.appliedCharges!) {
        debugPrint(
            '💰 Charge: ${charge.name}, Type: ${charge.type}, Value: ${charge.value}, Amount: ${charge.amount}');
      }
    }

    final authController = Get.find<AuthController>();
    final restaurantName =
        authController.user.value?.username?.capitalizeFirstLetter() ??
            'Restaurant';
    final restaurantMobile =
        authController.user.value?.mobile?.capitalizeFirstLetter() ??
            'Restaurant';
    final restaurantEmail =
        authController.user.value?.email?.capitalizeFirstLetter() ??
            'Restaurant';

    pdf.addPage(
      pw.Page(
        pageFormat:
            const PdfPageFormat(80 * 2.83, double.infinity, marginAll: 5),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Logo Circle
              pw.Container(
                width: 60,
                height: 60,
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey800,
                  shape: pw.BoxShape.circle,
                ),
                child: pw.Center(
                  child: pw.Text(
                    restaurantName.isNotEmpty
                        ? restaurantName.substring(0, 1).toUpperCase()
                        : 'R',
                    style: pw.TextStyle(
                      fontSize: 32,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 8),

              // Restaurant Name
              pw.Text(
                restaurantName,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),

              // Restaurant Details
              pw.Text(
                'Location, City',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Tel: $restaurantMobile',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Email: $restaurantEmail',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'GST No: XXXXXXXXXXXX',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.SizedBox(height: 8),

              // INVOICE Header
              pw.Text(
                'INVOICE',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),

              // Invoice Details Row
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Invoice: ${invoice.id?.substring(0, 8) ?? 'N/A'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.Text(
                        'Name: ${invoice.user?.name ?? 'Guest'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        Helpers.format(DateTime.now(),
                            pattern: 'dd-MM-yyyy hh:mm a'),
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.Text(
                        'Mobile: ${invoice.user?.mobile ?? 'N/A'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 8),

              // Table Header
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(width: 1),
                    bottom: pw.BorderSide(width: 1),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text(
                        'ITEM',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'QTY',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'RATE',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'TOTAL',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Items
              ...((invoice.items ?? []).map((item) {
                final qty = item.quantity ?? 0;
                final rate = item.priceAtOrderTime ?? 0;
                final total = qty * rate;

                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                          item.name ?? '',
                          style: const pw.TextStyle(fontSize: 10),
                          maxLines: 2,
                          softWrap: true,
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          '$qty',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          rate.toStringAsFixed(0),
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          total.toStringAsFixed(0),
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                );
              })),

              pw.SizedBox(height: 4),

              // Summary Row: Total Items (under QTY) and Total Amount (under TOTAL)
              pw.Container(
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(width: 1, color: PdfColors.grey400),
                  ),
                ),
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 4, child: pw.SizedBox()),
                    // Total items count under QTY column
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        '${invoice.items?.length ?? 0}',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(flex: 2, child: pw.SizedBox()),
                    // Total amount under TOTAL column
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        invoice.charges?.subTotal?.toStringAsFixed(0) ?? '0',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 5),

              // Charges Section
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 0),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    // Sub Total
                    _buildChargeRow(
                        'Sub Total:',
                        invoice.charges?.subTotal?.toStringAsFixed(2) ??
                            '0.00'),
                    // Discount
                    _buildChargeRow(
                        'Discount:',
                        invoice.charges?.discount != null &&
                                invoice.charges!.discount! > 0
                            ? '-${invoice.charges!.discount!.toStringAsFixed(2)}'
                            : '0'),
                    // Applied Charges (CGST, SGST, Service Charge, etc.)
                    if (invoice.charges?.appliedCharges != null)
                      ...invoice.charges!.appliedCharges!.map(
                        (charge) {
                          String label = charge.name ?? '';
                          if (charge.type == 'percentage') {
                            label += ' (${charge.value}%)';
                          }
                          return _buildChargeRow(
                            '$label:',
                            charge.amount?.toStringAsFixed(2) ?? '0.00',
                          );
                        },
                      ),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),

              // Grand Total
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 8),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(width: 2),
                    bottom: pw.BorderSide(width: 2),
                  ),
                ),
                child: pw.Text(
                  'Grand Total : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),

              // Payment Mode
              pw.Text(
                'Payment Mode',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '${invoice.payment?.method?.capitalizeFirstLetter() ?? 'Cash'}: ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 12),

              // Footer
              pw.Text(
                'Powered by Jarro',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildChargeRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Container(
            width: 120,
            child: pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.right,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Container(
            width: 50,
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Generating invoice...',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
            const SizedBox(height: 16),
            const Text(
              'Failed to generate invoice',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewContent(BuildContext context, Uint8List pdfData) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isDesktop = width > 900;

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
                _buildVerticalActionButton(
                  icon: Icons.print,
                  label: 'Print Invoice',
                  color: AppColors.primary,
                  onPressed: () => Printing.layoutPdf(
                    onLayout: (format) async => pdfData,
                  ),
                ),
                // Share button hidden on desktop
                if (!Helpers.isDesktop) ...[
                  const SizedBox(height: 12),
                  _buildVerticalActionButton(
                    icon: Icons.share,
                    label: 'Share',
                    color: AppColors.green,
                    onPressed: () => Printing.sharePdf(
                      bytes: pdfData,
                      filename: 'invoice_${invoiceResponse.invoice?.id}.pdf',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (Helpers.isDesktop) const SizedBox(height: 12),
                _buildVerticalActionButton(
                  icon: Icons.download,
                  label: 'Download',
                  color: Colors.blue,
                  onPressed: () async {
                    await Printing.sharePdf(
                      bytes: pdfData,
                      filename: 'invoice_${invoiceResponse.invoice?.id}.pdf',
                    );
                    Helpers.showSnackBar('Invoice downloaded');
                  },
                ),
              ],
            ),
          ),

          // Right side: Receipt preview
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
                  child: PdfPreview(
                    build: (format) async => pdfData,
                    maxPageWidth: 350,
                    dpi: 300,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    allowPrinting: false,
                    allowSharing: false,
                    pdfFileName: 'invoice_${invoiceResponse.invoice?.id}.pdf',
                    scrollViewDecoration: const BoxDecoration(
                      color: Colors.white,
                    ),
                    actions: const [], // Remove default action buttons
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
              _buildCompactActionButton(
                icon: Icons.print,
                label: 'Print',
                onPressed: () => Printing.layoutPdf(
                  onLayout: (format) async => pdfData,
                ),
              ),
              // Share button only on mobile
              if (!Helpers.isDesktop)
                _buildCompactActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  onPressed: () => Printing.sharePdf(
                    bytes: pdfData,
                    filename: 'invoice_${invoiceResponse.invoice?.id}.pdf',
                  ),
                ),
              _buildCompactActionButton(
                icon: Icons.download,
                label: 'Download',
                onPressed: () async {
                  await Printing.sharePdf(
                    bytes: pdfData,
                    filename: 'invoice_${invoiceResponse.invoice?.id}.pdf',
                  );
                  Helpers.showSnackBar('Invoice downloaded');
                },
              ),
            ],
          ),
        ),

        // PDF Preview - fits in remaining space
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
              child: PdfPreview(
                build: (format) async => pdfData,
                maxPageWidth: 350,
                dpi: 300,
                canChangePageFormat: false,
                canChangeOrientation: false,
                allowPrinting: false,
                allowSharing: false,
                pdfFileName: 'invoice_${invoiceResponse.invoice?.id}.pdf',
                scrollViewDecoration: const BoxDecoration(
                  color: Colors.white,
                ),
                actions: const [], // Remove default action buttons
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
