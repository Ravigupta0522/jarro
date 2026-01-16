import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart';

Future<Uint8List> generateCommonInvoicePdf({
  required String restaurantName,
  String? restaurantAddress,
  required String invoiceId,
  required String customerName,
  required String customerMobile,
  required DateTime invoiceDate,
  required List<Map<String, dynamic>> items,
  required Map<String, dynamic> charges,
  required Map<String, dynamic> payment,
}) async {
  final pdf = pw.Document();

  String fmt(num? v) => (v ?? 0).toStringAsFixed(2);

  pw.Widget buildHeader() => pw.Center(
        child: pw.Column(
          children: [
            pw.Text(
              restaurantName,
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            if ((restaurantAddress ?? '').isNotEmpty)
              pw.Text(
                restaurantAddress!.replaceAll('\n', ' '),
                style: const pw.TextStyle(fontSize: 7),
                textAlign: pw.TextAlign.center,
              ),
          ],
        ),
      );

  pw.Widget buildCustomerInfo() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Invoice ID: $invoiceId',
              style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 3),
          pw.Text('Customer: $customerName',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Mobile: $customerMobile',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            'Date: ${Helpers.format(invoiceDate, pattern: "dd-MM-yyyy")}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      );

  pw.Widget buildTableHeader() => pw.Row(
        children: [
          _col('No.', flex: 2, bold: true),
          _col('Item', flex: 8, bold: true),
          _col('Qty.', flex: 3, align: pw.TextAlign.right, bold: true),
          _col('Price', flex: 3, align: pw.TextAlign.right, bold: true),
          _col('Amount', flex: 3, align: pw.TextAlign.right, bold: true),
        ],
      );

  List<pw.Widget> buildItems() => items.asMap().entries.map((e) {
        final i = e.key + 1;
        final item = e.value;
        return pw.Row(
          children: [
            _col('$i', flex: 2),
            _col(item['name'] ?? '', flex: 8),
            _col((item['quantity'] ?? 0).toString(),
                flex: 3, align: pw.TextAlign.right),
            _col(fmt(item['price']), flex: 3, align: pw.TextAlign.right),
            _col(fmt(item['total']), flex: 3, align: pw.TextAlign.right),
          ],
        );
      }).toList();

  List<pw.Widget> buildCharges() {
    final widgets = <pw.Widget>[
      _amountRow('Subtotal', charges['subTotal']),
    ];

    if (charges['taxes'] is List) {
      for (var tax in charges['taxes']) {
        final amount = tax['amount'];
        if (amount != null && amount > 0) {
          widgets.add(_amountRow(
              '${tax['name']} (${tax['percentage'] ?? ''})', amount));
        }
      }
    }

    final serviceCharge = charges['serviceCharge'];
    if (serviceCharge != null && serviceCharge > 0) {
      widgets.add(_amountRow('Service Charge', serviceCharge));
    }

    final tableCharge = charges['tableCharge'];
    if (tableCharge != null && tableCharge > 0) {
      widgets.add(_amountRow('Table Charge', tableCharge));
    }

    final discount = charges['discount'];
    if (discount != null && discount > 0) {
      widgets.add(_amountRow('Discount', discount));
    }

    return widgets;
  }

  pw.Widget buildFooter() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Divider(),
          _amountRow('Grand Total', charges['grandTotal'], bold: true),
          pw.SizedBox(height: 6),
          pw.Text(
            'Payment: ${payment['method'] ?? ''} - ${payment['status'] ?? ''}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      );

  // 🔹 Page Layout
  pdf.addPage(
    pw.Page(
      pageFormat: const PdfPageFormat(80 * 2.83, double.infinity, marginAll: 8),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          buildHeader(),
          pw.Divider(),
          buildCustomerInfo(),
          pw.Divider(),
          buildTableHeader(),
          pw.Divider(),
          ...buildItems(),
          pw.Divider(),
          ...buildCharges(),
          buildFooter(),
        ],
      ),
    ),
  );

  return pdf.save();
}

/// 🔹 Helper to create a table cell
pw.Widget _col(
  String text, {
  int flex = 1,
  pw.TextAlign align = pw.TextAlign.left,
  bool bold = false,
}) =>
    pw.Expanded(
      flex: flex,
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontStyle: bold ? pw.FontStyle.italic : pw.FontStyle.normal,
        ),
      ),
    );

/// 🔹 Helper to create amount rows
pw.Widget _amountRow(String label, dynamic value, {bool bold = false}) {
  final style = pw.TextStyle(
    fontSize: 10,
    fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
  );
  String formatted = (value == null) ? '0.00' : value.toStringAsFixed(2);
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text('$label:', style: style),
      pw.Text(formatted, style: style),
    ],
  );
}
