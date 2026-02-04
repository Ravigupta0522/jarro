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
                restaurantAddress!.replaceAll('\n', AppStrings.space),
                style: const pw.TextStyle(fontSize: 7),
                textAlign: pw.TextAlign.center,
              ),
          ],
        ),
      );

  pw.Widget buildCustomerInfo() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('${AppStrings.invoiceId}${AppStrings.colon} $invoiceId',
              style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 3),
          pw.Text('${AppStrings.name}${AppStrings.colon} $customerName',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('${AppStrings.mobile}${AppStrings.colon} $customerMobile',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            '${AppStrings.date}${AppStrings.colon} ${Helpers.format(invoiceDate, pattern: AppStrings.dateFormat)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      );

  pw.Widget buildTableHeader() => pw.Row(
        children: [
          _col(AppStrings.sNo, flex: 2, bold: true),
          _col(AppStrings.item, flex: 8, bold: true),
          _col(AppStrings.qty, flex: 3, align: pw.TextAlign.right, bold: true),
          _col(AppStrings.price,
              flex: 3, align: pw.TextAlign.right, bold: true),
          _col(AppStrings.total,
              flex: 3, align: pw.TextAlign.right, bold: true),
        ],
      );

  List<pw.Widget> buildItems() => items.asMap().entries.map((e) {
        final i = e.key + 1;
        final item = e.value;
        return pw.Row(
          children: [
            _col('$i', flex: 2),
            _col(item[AppStrings.keyName] ?? '', flex: 8),
            _col((item[AppStrings.keyQuantity] ?? 0).toString(),
                flex: 3, align: pw.TextAlign.right),
            _col(fmt(item[AppStrings.keyPrice]),
                flex: 3, align: pw.TextAlign.right),
            _col(fmt(item[AppStrings.keyTotal]),
                flex: 3, align: pw.TextAlign.right),
          ],
        );
      }).toList();

  List<pw.Widget> buildCharges() {
    final widgets = <pw.Widget>[
      _amountRow(AppStrings.subTotal, charges[AppStrings.keySubTotal]),
    ];

    if (charges[AppStrings.keyTaxes] is List) {
      for (var tax in charges[AppStrings.keyTaxes]) {
        final amount = tax[AppStrings.keyAmount];
        if (amount != null && amount > 0) {
          widgets.add(_amountRow(
              '${tax[AppStrings.keyName]} (${tax[AppStrings.keyPercentage] ?? ''})',
              amount));
        }
      }
    }

    final serviceCharge = charges[AppStrings.keyServiceCharge];
    if (serviceCharge != null && serviceCharge > 0) {
      widgets.add(_amountRow(AppStrings.serviceCharge, serviceCharge));
    }

    final tableCharge = charges[AppStrings.keyTableCharge];
    if (tableCharge != null && tableCharge > 0) {
      widgets.add(_amountRow(AppStrings.tableCharge, tableCharge));
    }

    final discount = charges[AppStrings.keyDiscount];
    if (discount != null && discount > 0) {
      widgets.add(_amountRow(AppStrings.discount, discount));
    }

    return widgets;
  }

  pw.Widget buildFooter() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Divider(),
          _amountRow(AppStrings.grandTotal, charges[AppStrings.keyGrandTotal],
              bold: true),
          pw.SizedBox(height: 6),
          pw.Text(
            '${AppStrings.paymentMethod}${AppStrings.colon} ${payment[AppStrings.keyMethod] ?? ''} ${AppStrings.hyphen} ${payment[AppStrings.keyStatus] ?? ''}',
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
  String formatted =
      (value == null) ? AppStrings.zeroAmount : value.toStringAsFixed(2);
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text('$label${AppStrings.colon}', style: style),
      pw.Text(formatted, style: style),
    ],
  );
}
