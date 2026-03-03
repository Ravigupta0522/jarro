import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Items table: header row + item rows + totals row
pw.Widget buildInvoiceItemsTable(List<invoice_model.Item> items) {
  return pw.Column(
    children: [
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
            _headerCell(AppStrings.itemUpper, flex: 4),
            _headerCell(AppStrings.qtyUpper,
                flex: 1, align: pw.TextAlign.center),
            _headerCell(AppStrings.rateUpper,
                flex: 2, align: pw.TextAlign.right),
            _headerCell(AppStrings.totalUpper,
                flex: 2, align: pw.TextAlign.right),
          ],
        ),
      ),

      // Item Rows
      ...items.map((item) => pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 3),
            child: pw.Row(
              children: [
                _cell(item.name ?? '', flex: 4),
                _cell('${item.quantity ?? 0}',
                    flex: 1, align: pw.TextAlign.center),
                _cell('${item.priceAtOrderTime ?? 0}',
                    flex: 2, align: pw.TextAlign.right),
                _cell('${item.total ?? 0}', flex: 2, align: pw.TextAlign.right),
              ],
            ),
          )),

      pw.SizedBox(height: 8),

      // Divider
      pw.Container(height: 1, color: const PdfColor(0.69, 0.69, 0.69)),
      pw.SizedBox(height: 6),

      // Totals Row
      pw.Row(
        children: [
          pw.Expanded(flex: 4, child: pw.Container()),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '${items.fold<num>(0, (sum, item) => sum + (item.quantity ?? 0))}',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(flex: 2, child: pw.Container()),
          pw.Expanded(
            flex: 2,
            child: pw.Text(
              '${items.fold<num>(0, (sum, item) => sum + (item.total ?? 0))}',
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 10),
    ],
  );
}

pw.Widget _headerCell(String text, {required int flex, pw.TextAlign? align}) {
  return pw.Expanded(
    flex: flex,
    child: pw.Text(
      text,
      textAlign: align ?? pw.TextAlign.left,
      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
    ),
  );
}

pw.Widget _cell(String text, {required int flex, pw.TextAlign? align}) {
  return pw.Expanded(
    flex: flex,
    child: pw.Text(
      text,
      textAlign: align ?? pw.TextAlign.left,
      style: const pw.TextStyle(fontSize: 10),
    ),
  );
}
