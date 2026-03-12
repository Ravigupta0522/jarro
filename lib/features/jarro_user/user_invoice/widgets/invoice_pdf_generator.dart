import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

class InvoicePdfGenerator {
  static Future<Uint8List> generate(invoice_model.Data invoice) async {
    final pdf = pw.Document();

    final restaurantName =
        invoice.restaurant?.name ?? AppStrings.defaultRestaurantName.tr;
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
                  '${AppStrings.tel.tr}${AppStrings.colon.tr} $restaurantPhone',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              pw.SizedBox(height: 8),

              // INVOICE Header
              pw.Text(
                AppStrings.invoiceHeader.tr,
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
                        '${AppStrings.keyName.tr}${AppStrings.colon.tr} ${invoice.customer?.name ?? AppStrings.guest.tr}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.Text(
                        '${AppStrings.invoice.tr}${AppStrings.colon.tr} ${invoice.invoiceId?.substring(0, 8) ?? AppStrings.na.tr}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        '${AppStrings.mobile.tr}${AppStrings.colon.tr} ${invoice.customer?.mobile ?? AppStrings.na.tr}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.Text(
                        Helpers.format(invoice.invoiceDate,
                            pattern: AppStrings.dateTimeFormat.tr),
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
                        AppStrings.itemUpper.tr,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        AppStrings.qtyUpper.tr,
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
                        AppStrings.rateUpper.tr,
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
                        AppStrings.totalUpper.tr,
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
                      '${AppStrings.discount.tr} ${AppStrings.colon.tr}',
                      '-${invoice.charges?.discount?.toStringAsFixed(2) ?? '0.00'}',
                    ),
                  _buildChargeRow(
                    '${AppStrings.subTotal.tr} ${AppStrings.colon.tr}',
                    invoice.charges?.subTotal?.toStringAsFixed(2) ?? '0.00',
                  ),
                  ...?invoice.charges?.taxes
                      ?.where((tax) => (tax.amount ?? 0) > 0)
                      .map(
                        (tax) => _buildChargeRow(
                          '${tax.name} (${tax.percentage}${AppStrings.percentSymbol.tr}) ${AppStrings.colon.tr}',
                          tax.amount?.toStringAsFixed(2) ?? '0.00',
                        ),
                      ),
                  if ((invoice.charges?.serviceCharge ?? 0) > 0)
                    _buildChargeRow(
                      '${AppStrings.serviceCharge.tr} ${AppStrings.colon.tr}',
                      invoice.charges?.serviceCharge?.toStringAsFixed(2) ??
                          '0.00',
                    ),
                  if ((invoice.charges?.tableCharge ?? 0) > 0)
                    _buildChargeRow(
                      '${AppStrings.tableCharge.tr} ${AppStrings.colon.tr}',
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
                    '${AppStrings.grandTotal.tr} ${AppStrings.colon.tr} ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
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
                  AppStrings.paymentMode.tr,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  '${invoice.payment?.method?.capitalizeFirstLetter() ?? AppStrings.cash.tr} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.SizedBox(height: 14),

              // Footer
              pw.Center(
                child: pw.Text(
                  AppStrings.thankYouVisitAgain.tr,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  AppStrings.poweredByJarro.tr,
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

  static pw.Widget _buildChargeRow(String label, String value) {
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
}
