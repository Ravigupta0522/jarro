import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class InvoicePdfHelper {
  static Future<Uint8List> generatePdf(Invoice? invoice) async {
    final pdf = pw.Document();
    if (invoice == null) return pdf.save();

    final authController = Get.find<AuthController>();
    final restaurantName =
        authController.restaurant.value?.name?.capitalizeFirstLetter() ?? '';
    final restaurantAddress = authController.restaurant.value?.address ?? '';
    final restaurantPhone = authController.restaurant.value?.phone ?? '';
    final restaurantEmail =
        authController.user.value?.email?.capitalizeFirstLetter() ?? '';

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

              // Restaurant Name (Centered)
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
              if (restaurantAddress.isNotEmpty)
                pw.Text(
                  restaurantAddress.replaceAll('\n', ', '),
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
              if (restaurantPhone.isNotEmpty)
                pw.Text(
                  'Tel: $restaurantPhone',
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
              if (restaurantEmail.isNotEmpty)
                pw.Text(
                  'Email: $restaurantEmail',
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
              if (authController.paymentSettings.value?.gstNumber != null &&
                  authController.paymentSettings.value!.gstNumber!.isNotEmpty)
                pw.Text(
                  'GST No: ${authController.paymentSettings.value!.gstNumber}',
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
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

              // Summary Row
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
                        '${(invoice.items ?? []).fold<int>(0, (sum, item) => sum + (item.quantity ?? 0).toInt())}',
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
                    if (invoice.charges?.discount != null &&
                        invoice.charges!.discount! > 0)
                      _buildChargeRow('Discount:',
                          '-${invoice.charges!.discount!.toStringAsFixed(2)}'),
                    // Applied Charges (CGST, SGST, Service Charge, etc.)
                    if (invoice.charges?.appliedCharges != null)
                      ...invoice.charges!.appliedCharges!
                          .where((charge) => (charge.amount ?? 0) > 0)
                          .map(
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

  static pw.Widget _buildChargeRow(String label, String value) {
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
}
