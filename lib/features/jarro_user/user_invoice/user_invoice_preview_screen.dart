import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/core/services/web_share_service.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_common_appbar.dart';

class UserInvoicePreviewScreen extends StatelessWidget {
  final invoice_model.UserInvoiceDetailsResponse invoiceResponse;
  const UserInvoicePreviewScreen({super.key, required this.invoiceResponse});

  @override
  Widget build(BuildContext context) {
    final invoice = invoiceResponse.data;
    if (invoice == null) {
      return AppScaffold(
        appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
        body: _buildEmptyState(),
      );
    }

    return AppScaffold(
      backgroundColor: AppColors.white,
      appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
      body: Column(
        children: [
          // Main Content - Direct widget preview (no PDF generation on load)
          Expanded(
            child: _buildPreviewContent(context, invoice),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> _generatePdf(invoice_model.Data invoice) async {
    final pdf = pw.Document();

    final restaurantName = invoice.restaurant?.name ?? 'Restaurant';
    final restaurantAddress = invoice.restaurant?.address ?? '';
    final restaurantPhone = invoice.restaurant?.phone ?? '';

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
                    restaurantName.substring(0, 1).toUpperCase(),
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
              pw.Center(
                child: pw.Text(
                  restaurantName,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),

              // Restaurant Details
              pw.Text(
                restaurantAddress.replaceAll('\n', ', '),
                style: const pw.TextStyle(fontSize: 9),
                textAlign: pw.TextAlign.center,
              ),
              if (restaurantPhone.isNotEmpty)
                pw.Text(
                  'Tel: $restaurantPhone',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              pw.SizedBox(height: 8),

              // INVOICE Header
              pw.Text(
                'INVOICE',
                style: pw.TextStyle(
                  fontSize: 12,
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
                        'Name: ${invoice.customer?.name ?? 'Guest'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.Text(
                        'Invoice: ${invoice.invoiceId?.substring(0, 8) ?? 'N/A'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Mobile: ${invoice.customer?.mobile ?? 'N/A'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.Text(
                        Helpers.format(invoice.invoiceDate,
                            pattern: 'dd-MM-yyyy hh:mm a'),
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
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                          item.name ?? '',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          '${item.quantity ?? 0}',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          '${item.priceAtOrderTime ?? 0}',
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          '${item.total ?? 0}',
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                );
              })),

              pw.SizedBox(height: 8),

              // Divider line
              pw.Container(
                height: 1,
                color: PdfColors.grey400,
              ),
              pw.SizedBox(height: 6),

              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Container(),
                  ),
                  // Total Quantity under QTY column
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      '${invoice.items?.fold<num>(0, (sum, item) => sum + (item.quantity ?? 0)) ?? 0}',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  // Empty space for RATE column
                  pw.Expanded(
                    flex: 2,
                    child: pw.Container(),
                  ),
                  // Total Amount under TOTAL column
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      '${invoice.items?.fold<num>(0, (sum, item) => sum + (item.total ?? 0)) ?? 0}',
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),

              // Charges Section - Right aligned
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  if ((invoice.charges?.discount ?? 0) > 0)
                    _buildChargeRow(
                      'Discount :',
                      '-${invoice.charges?.discount?.toStringAsFixed(2) ?? '0.00'}',
                    ),
                  _buildChargeRow(
                    'Sub Total :',
                    invoice.charges?.subTotal?.toStringAsFixed(2) ?? '0.00',
                  ),
                  ...?invoice.charges?.taxes
                      ?.where((tax) => (tax.amount ?? 0) > 0)
                      .map(
                        (tax) => _buildChargeRow(
                          '${tax.name} (${tax.percentage}%) :',
                          tax.amount?.toStringAsFixed(2) ?? '0.00',
                        ),
                      ),
                  if ((invoice.charges?.serviceCharge ?? 0) > 0)
                    _buildChargeRow(
                      'Service Charge :',
                      invoice.charges?.serviceCharge?.toStringAsFixed(2) ??
                          '0.00',
                    ),
                  if ((invoice.charges?.tableCharge ?? 0) > 0)
                    _buildChargeRow(
                      'Table Charge :',
                      invoice.charges?.tableCharge?.toStringAsFixed(2) ??
                          '0.00',
                    ),
                ],
              ),
              pw.SizedBox(height: 10),

              // Grand Total with border
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 6),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(width: 1.5),
                    bottom: pw.BorderSide(width: 1.5),
                  ),
                ),
                child: pw.Center(
                  child: pw.Text(
                    'Grand Total : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 10),

              // Payment Mode
              pw.Center(
                child: pw.Text(
                  'Payment Mode',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  '${invoice.payment?.method?.capitalizeFirstLetter() ?? 'Cash'} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.SizedBox(height: 14),

              // Footer
              pw.Center(
                child: pw.Text(
                  'Thank You! Visit Again',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'Powered by Jarro',
                  style: const pw.TextStyle(fontSize: 9),
                ),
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
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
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
          pw.SizedBox(width: 12),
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

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              AppStrings.noInvoiceFound,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to generate PDF with loading indicator
  Future<Uint8List?> _generatePdfWithLoading(invoice_model.Data invoice) async {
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

  Widget _buildPreviewContent(
      BuildContext context, invoice_model.Data invoice) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isMobile = Helpers.isMobile;
    final isDesktop = Helpers.isDesktop;

    if (isDesktop && width > 900) {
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
                const SizedBox(height: 12),
                _buildVerticalActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  color: AppColors.green,
                  onPressed: () async {
                    final pdfData = await _generatePdfWithLoading(invoice);
                    if (pdfData != null) {
                      final filename =
                          'invoice_${invoice.invoiceId ?? 'receipt'}.pdf';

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
                _buildVerticalActionButton(
                  icon: Icons.download,
                  label: 'Download',
                  color: Colors.blue,
                  onPressed: () async {
                    final pdfData = await _generatePdfWithLoading(invoice);
                    if (pdfData != null) {
                      final filename =
                          'invoice_${invoice.invoiceId ?? 'receipt'}.pdf';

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
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 16,
            vertical: 8,
          ),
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
                icon: isMobile ? Icons.share : Icons.download,
                label: isMobile ? 'Share' : 'Download',
                onPressed: () async {
                  final pdfData = await _generatePdfWithLoading(invoice);
                  if (pdfData != null) {
                    final filename =
                        'invoice_${invoice.invoiceId ?? 'receipt'}.pdf';

                    if (kIsWeb) {
                      if (isMobile) {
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
                      if (!isMobile) {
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
              child: _buildInvoiceWidget(invoice),
            ),
          ),
        ),
      ],
    );
  }

  // Flutter Widget version of invoice (for instant preview)
  Widget _buildInvoiceWidget(invoice_model.Data invoice) {
    final restaurantName = invoice.restaurant?.name ?? 'Restaurant';
    final restaurantAddress = invoice.restaurant?.address ?? '';
    final restaurantPhone = invoice.restaurant?.phone ?? '';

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
                  restaurantName.substring(0, 1).toUpperCase(),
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
            Center(
              child: Text(
                restaurantName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Restaurant Details
            Text(
              restaurantAddress.replaceAll('\n', ', '),
              style: const TextStyle(fontSize: 9),
              textAlign: TextAlign.center,
            ),
            if (restaurantPhone.isNotEmpty)
              Text(
                'Tel: $restaurantPhone',
                style: const TextStyle(fontSize: 9),
              ),
            const SizedBox(height: 8),

            // INVOICE Header
            const Text(
              'INVOICE',
              style: TextStyle(
                fontSize: 12,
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
                      'Name: ${invoice.customer?.name ?? 'Guest'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      'Invoice: ${invoice.invoiceId?.substring(0, 8) ?? 'N/A'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Mobile: ${invoice.customer?.mobile ?? 'N/A'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      Helpers.format(invoice.invoiceDate,
                          pattern: 'dd-MM-yyyy hh:mm a'),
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
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        item.name ?? '',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${item.quantity ?? 0}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${item.priceAtOrderTime ?? 0}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${item.total ?? 0}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              );
            })),

            const SizedBox(height: 8),

            // Divider line
            Container(
              height: 1,
              color: Colors.grey,
            ),
            const SizedBox(height: 6),

            Row(
              children: [
                const Expanded(
                  flex: 4,
                  child: SizedBox(),
                ),
                // Total Quantity under QTY column
                Expanded(
                  flex: 1,
                  child: Text(
                    '${invoice.items?.fold<num>(0, (sum, item) => sum + (item.quantity ?? 0)) ?? 0}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Empty space for RATE column
                const Expanded(
                  flex: 2,
                  child: SizedBox(),
                ),
                // Total Amount under TOTAL column
                Expanded(
                  flex: 2,
                  child: Text(
                    '${invoice.items?.fold<num>(0, (sum, item) => sum + (item.total ?? 0)) ?? 0}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Charges Section - Right aligned
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if ((invoice.charges?.discount ?? 0) > 0)
                  _buildChargeRowWidget(
                    'Discount :',
                    '-${invoice.charges?.discount?.toStringAsFixed(2) ?? '0.00'}',
                  ),
                _buildChargeRowWidget(
                  'Sub Total :',
                  invoice.charges?.subTotal?.toStringAsFixed(2) ?? '0.00',
                ),
                ...?invoice.charges?.taxes?.map(
                  (tax) => _buildChargeRowWidget(
                    '${tax.name} (${tax.percentage}%) :',
                    tax.amount?.toStringAsFixed(2) ?? '0.00',
                  ),
                ),
                if ((invoice.charges?.serviceCharge ?? 0) > 0)
                  _buildChargeRowWidget(
                    'Service Charge :',
                    invoice.charges?.serviceCharge?.toStringAsFixed(2) ??
                        '0.00',
                  ),
                if ((invoice.charges?.tableCharge ?? 0) > 0)
                  _buildChargeRowWidget(
                    'Table Charge :',
                    invoice.charges?.tableCharge?.toStringAsFixed(2) ?? '0.00',
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Grand Total with border
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: 1.5),
                  bottom: BorderSide(width: 1.5),
                ),
              ),
              child: Center(
                child: Text(
                  'Grand Total : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Payment Mode
            const Center(
              child: Text(
                'Payment Mode',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '${invoice.payment?.method?.capitalizeFirstLetter() ?? 'Cash'} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(fontSize: 10),
              ),
            ),
            const SizedBox(height: 14),

            // Footer
            const Center(
              child: Text(
                'Thank You! Visit Again',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text(
                'Powered by Jarro',
                style: TextStyle(fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for Flutter widget charge rows
  Widget _buildChargeRowWidget(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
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
          const SizedBox(width: 12),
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
