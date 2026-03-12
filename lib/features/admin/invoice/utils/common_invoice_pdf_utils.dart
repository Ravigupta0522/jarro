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
                restaurantAddress!.replaceAll('\n', AppStrings.space.tr),
                style: const pw.TextStyle(fontSize: 7),
                textAlign: pw.TextAlign.center,
              ),
          ],
        ),
      );

  pw.Widget buildCustomerInfo() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('${AppStrings.invoiceId.tr}${AppStrings.colon.tr} $invoiceId',
              style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 3),
          pw.Text('${AppStrings.name.tr}${AppStrings.colon.tr} $customerName',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('${AppStrings.mobile.tr}${AppStrings.colon.tr} $customerMobile',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            '${AppStrings.date.tr}${AppStrings.colon.tr} ${Helpers.format(invoiceDate, pattern: AppStrings.dateFormat.tr)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      );

  pw.Widget buildTableHeader() => pw.Row(
        children: [
          _col(AppStrings.sNo.tr, flex: 2, bold: true),
          _col(AppStrings.item.tr, flex: 8, bold: true),
          _col(AppStrings.qty.tr, flex: 3, align: pw.TextAlign.right, bold: true),
          _col(AppStrings.price.tr,
              flex: 3, align: pw.TextAlign.right, bold: true),
          _col(AppStrings.total.tr,
              flex: 3, align: pw.TextAlign.right, bold: true),
        ],
      );

  List<pw.Widget> buildItems() => items.asMap().entries.map((e) {
        final i = e.key + 1;
        final item = e.value;
        return pw.Row(
          children: [
            _col('$i', flex: 2),
            _col(item[AppStrings.keyName.tr] ?? '', flex: 8),
            _col((item[AppStrings.keyQuantity.tr] ?? 0).toString(),
                flex: 3, align: pw.TextAlign.right),
            _col(fmt(item[AppStrings.keyPrice.tr]),
                flex: 3, align: pw.TextAlign.right),
            _col(fmt(item[AppStrings.keyTotal.tr]),
                flex: 3, align: pw.TextAlign.right),
          ],
        );
      }).toList();

  List<pw.Widget> buildCharges() {
    final widgets = <pw.Widget>[
      _amountRow(AppStrings.subTotal.tr, charges[AppStrings.keySubTotal.tr]),
    ];

    if (charges[AppStrings.keyTaxes.tr] is List) {
      for (var tax in charges[AppStrings.keyTaxes.tr]) {
        final amount = tax[AppStrings.keyAmount.tr];
        if (amount != null && amount > 0) {
          widgets.add(_amountRow(
              '${tax[AppStrings.keyName.tr]} (${tax[AppStrings.keyPercentage.tr] ?? ''})',
              amount));
        }
      }
    }

    final serviceCharge = charges[AppStrings.keyServiceCharge.tr];
    if (serviceCharge != null && serviceCharge > 0) {
      widgets.add(_amountRow(AppStrings.serviceCharge.tr, serviceCharge));
    }

    final tableCharge = charges[AppStrings.keyTableCharge.tr];
    if (tableCharge != null && tableCharge > 0) {
      widgets.add(_amountRow(AppStrings.tableCharge.tr, tableCharge));
    }

    final discount = charges[AppStrings.keyDiscount.tr];
    if (discount != null && discount > 0) {
      widgets.add(_amountRow(AppStrings.discount.tr, discount));
    }

    return widgets;
  }

  pw.Widget buildFooter() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Divider(),
          _amountRow(AppStrings.grandTotal.tr, charges[AppStrings.keyGrandTotal.tr],
              bold: true),
          pw.SizedBox(height: 6),
          pw.Text(
            '${AppStrings.paymentMethod.tr}${AppStrings.colon.tr} ${payment[AppStrings.keyMethod.tr] ?? ''} ${AppStrings.hyphen.tr} ${payment[AppStrings.keyStatus.tr] ?? ''}',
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
      (value == null) ? AppStrings.zeroAmount.tr : value.toStringAsFixed(2);
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text('$label${AppStrings.colon.tr}', style: style),
      pw.Text(formatted, style: style),
    ],
  );
}
