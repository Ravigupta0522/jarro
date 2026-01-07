import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/core/services/web_share_service.dart';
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
          // Main Content - Direct widget preview (no PDF generation on load)
          Expanded(
            child: _buildPreviewContent(context),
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

  // Flutter Widget version of invoice (for instant preview)
  Widget _buildInvoiceWidget(Invoice? invoice) {
    if (invoice == null) {
      return const Center(child: Text('No invoice data'));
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

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Circle
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  restaurantName.isNotEmpty
                      ? restaurantName.substring(0, 1).toUpperCase()
                      : 'R',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Restaurant Name
            Text(
              restaurantName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),

            // Restaurant Details
            const Text(
              'Location, City',
              style: TextStyle(fontSize: 9),
            ),
            Text(
              'Tel: $restaurantMobile',
              style: const TextStyle(fontSize: 9),
            ),
            Text(
              'Email: $restaurantEmail',
              style: const TextStyle(fontSize: 9),
            ),
            const Text(
              'GST No: XXXXXXXXXXXX',
              style: TextStyle(fontSize: 9),
            ),
            const SizedBox(height: 8),

            // INVOICE Header
            const Text(
              'INVOICE',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Invoice Details Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice: ${invoice.id?.substring(0, 8) ?? 'N/A'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      'Name: ${invoice.user?.name ?? 'Guest'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Helpers.format(DateTime.now(),
                          pattern: 'dd-MM-yyyy hh:mm a'),
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      'Mobile: ${invoice.user?.mobile ?? 'N/A'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: 1),
                  bottom: BorderSide(width: 1),
                ),
              ),
              child: const Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      'ITEM',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'QTY',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'RATE',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'TOTAL',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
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

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        item.name ?? '',
                        style: const TextStyle(fontSize: 10),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '$qty',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        rate.toStringAsFixed(0),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        total.toStringAsFixed(0),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              );
            })),

            const SizedBox(height: 4),

            // Summary Row
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: 1, color: Colors.grey),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(flex: 4, child: SizedBox()),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${invoice.items?.length ?? 0}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Expanded(flex: 2, child: SizedBox()),
                  Expanded(
                    flex: 2,
                    child: Text(
                      invoice.charges?.subTotal?.toStringAsFixed(0) ?? '0',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 5),

            // Charges Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Sub Total
                  _buildChargeRowWidget('Sub Total:',
                      invoice.charges?.subTotal?.toStringAsFixed(2) ?? '0.00'),
                  // Discount
                  _buildChargeRowWidget(
                      'Discount:',
                      invoice.charges?.discount != null &&
                              invoice.charges!.discount! > 0
                          ? '-${invoice.charges!.discount!.toStringAsFixed(2)}'
                          : '0'),
                  // Applied Charges
                  if (invoice.charges?.appliedCharges != null)
                    ...invoice.charges!.appliedCharges!.map(
                      (charge) {
                        String label = charge.name ?? '';
                        if (charge.type == 'percentage') {
                          label += ' (${charge.value}%)';
                        }
                        return _buildChargeRowWidget(
                          '$label:',
                          charge.amount?.toStringAsFixed(2) ?? '0.00',
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Grand Total
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: 2),
                  bottom: BorderSide(width: 2),
                ),
              ),
              child: Text(
                'Grand Total : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Payment Mode
            const Text(
              'Payment Mode',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${invoice.payment?.method?.capitalizeFirstLetter() ?? 'Cash'}: ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
              style: const TextStyle(fontSize: 10),
            ),
            const SizedBox(height: 12),

            // Footer
            const Text(
              'Powered by Jarro',
              style: TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for Flutter widget charge rows
  Widget _buildChargeRowWidget(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 50,
            child: Text(
              value,
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  // Helper to generate PDF with loading indicator
  Future<Uint8List?> _generatePdfWithLoading(Invoice? invoice) async {
    try {
      // Show loading dialog
      Get.dialog(
        const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Generating PDF...'),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Generate PDF
      final pdfData = await _generatePdf(invoice);

      // Close loading dialog
      Get.back();

      return pdfData;
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Helpers.showSnackBar('Failed to generate PDF: $e');
      return null;
    }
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
                _buildVerticalActionButton(
                  icon: Icons.print,
                  label: 'Print Invoice',
                  color: AppColors.primary,
                  onPressed: () async {
                    final pdfData = await _generatePdfWithLoading(invoice);
                    if (pdfData != null) {
                      await Printing.layoutPdf(
                        onLayout: (format) async => pdfData,
                      );
                    }
                  },
                ),
                // Share button hidden on desktop
                if (!Helpers.isDesktop) ...[
                  const SizedBox(height: 12),
                  _buildVerticalActionButton(
                    icon: Icons.share,
                    label: 'Share',
                    color: AppColors.green,
                    onPressed: () async {
                      final pdfData = await _generatePdfWithLoading(invoice);
                      if (pdfData != null) {
                        final filename = 'invoice_${invoice?.id}.pdf';

                        // Use Web Share API on web platform
                        if (kIsWeb) {
                          final success = await WebShareService.sharePdf(
                            bytes: pdfData,
                            filename: filename,
                          );
                          if (!success) {
                            Helpers.showSnackBar('Failed to share invoice');
                          }
                        } else {
                          // Use printing package on mobile/desktop apps
                          await Printing.sharePdf(
                            bytes: pdfData,
                            filename: filename,
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                if (Helpers.isDesktop) const SizedBox(height: 12),
                _buildVerticalActionButton(
                  icon: Icons.download,
                  label: 'Download',
                  color: Colors.blue,
                  onPressed: () async {
                    final pdfData = await _generatePdfWithLoading(invoice);
                    if (pdfData != null) {
                      final filename = 'invoice_${invoice?.id}.pdf';

                      if (kIsWeb) {
                        // Show loading while download happens
                        Get.dialog(
                          const Center(
                            child: Card(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(height: 16),
                                    Text('Downloading...'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          barrierDismissible: false,
                        );

                        await Future.delayed(const Duration(milliseconds: 300));

                        WebShareService.downloadPdf(
                          bytes: pdfData,
                          filename: filename,
                        );

                        Get.back();
                      } else {
                        // Use printing package on mobile/desktop apps
                        await Printing.sharePdf(
                          bytes: pdfData,
                          filename: filename,
                        );
                      }
                      Helpers.showSnackBar('Invoice downloaded');
                    }
                  },
                ),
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
                  child: _buildInvoiceWidget(invoice),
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
                onPressed: () async {
                  final pdfData = await _generatePdfWithLoading(invoice);
                  if (pdfData != null) {
                    await Printing.layoutPdf(
                      onLayout: (format) async => pdfData,
                    );
                  }
                },
              ),
              // Mobile: Show Share button | Desktop: Show Download button
              _buildCompactActionButton(
                icon: Helpers.isMobile ? Icons.share : Icons.download,
                label: Helpers.isMobile ? 'Share' : 'Download',
                onPressed: () async {
                  final pdfData = await _generatePdfWithLoading(invoice);
                  if (pdfData != null) {
                    final filename = 'invoice_${invoice?.id}.pdf';

                    if (kIsWeb) {
                      if (Helpers.isMobile) {
                        // Mobile Web: Share using Web Share API
                        final success = await WebShareService.sharePdf(
                          bytes: pdfData,
                          filename: filename,
                        );
                        if (!success) {
                          Helpers.showSnackBar('Failed to share invoice');
                        }
                      } else {
                        // Desktop Web: Download
                        // Show loading while download happens
                        Get.dialog(
                          const Center(
                            child: Card(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(height: 16),
                                    Text('Downloading...'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          barrierDismissible: false,
                        );

                        // Small delay to show loading
                        await Future.delayed(const Duration(milliseconds: 300));

                        WebShareService.downloadPdf(
                          bytes: pdfData,
                          filename: filename,
                        );

                        // Close loading dialog
                        Get.back();

                        Helpers.showSnackBar('Invoice downloaded');
                      }
                    } else {
                      // Native apps: Use printing package for share
                      await Printing.sharePdf(
                        bytes: pdfData,
                        filename: filename,
                      );
                      if (!Helpers.isMobile) {
                        Helpers.showSnackBar('Invoice downloaded');
                      }
                    }
                  }
                },
              ),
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
              child: _buildInvoiceWidget(invoice),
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
