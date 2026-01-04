import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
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
          // Main Content
          Expanded(
            child: FutureBuilder<Uint8List>(
              future: _generatePdf(invoice),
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
                  ...?invoice.charges?.taxes?.map(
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
                  onPressed: () => Printing.layoutPdf(
                    onLayout: (format) async => pdfData,
                  ),
                ),
                const SizedBox(height: 12),
                _buildVerticalActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  color: AppColors.green,
                  onPressed: () => Printing.sharePdf(
                    bytes: pdfData,
                    filename:
                        'invoice_${invoiceResponse.data?.invoiceId ?? 'receipt'}.pdf',
                  ),
                ),
                const SizedBox(height: 12),
                _buildVerticalActionButton(
                  icon: Icons.download,
                  label: 'Download',
                  color: Colors.blue,
                  onPressed: () async {
                    await Printing.sharePdf(
                      bytes: pdfData,
                      filename:
                          'invoice_${invoiceResponse.data?.invoiceId ?? 'receipt'}.pdf',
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
                    pdfFileName:
                        'invoice_${invoiceResponse.data?.invoiceId ?? 'receipt'}.pdf',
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
                onPressed: () => Printing.layoutPdf(
                  onLayout: (format) async => pdfData,
                ),
              ),
              _buildCompactActionButton(
                icon: Icons.share,
                label: 'Share',
                onPressed: () => Printing.sharePdf(
                  bytes: pdfData,
                  filename:
                      'invoice_${invoiceResponse.data?.invoiceId ?? 'receipt'}.pdf',
                ),
              ),
              _buildCompactActionButton(
                icon: Icons.download,
                label: 'Download',
                onPressed: () async {
                  await Printing.sharePdf(
                    bytes: pdfData,
                    filename:
                        'invoice_${invoiceResponse.data?.invoiceId ?? 'receipt'}.pdf',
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
              child: PdfPreview(
                build: (format) async => pdfData,
                maxPageWidth: 350,
                dpi: 300,
                canChangePageFormat: false,
                canChangeOrientation: false,
                allowPrinting: false,
                allowSharing: false,
                pdfFileName:
                    'invoice_${invoiceResponse.data?.invoiceId ?? 'receipt'}.pdf',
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
