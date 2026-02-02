import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/app_strings.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class PdfItemsTable extends pw.StatelessWidget {
  final List<Item> items;
  final String subTotal;

  PdfItemsTable({
    required this.items,
    required this.subTotal,
  });

  @override
  pw.Widget build(pw.Context context) {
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
              pw.Expanded(
                flex: 4,
                child: pw.Text(
                  AppStrings.item.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Expanded(
                flex: 1,
                child: pw.Text(
                  AppStrings.qty.toUpperCase(),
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
                  AppStrings.rate.toUpperCase(),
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
                  AppStrings.total.toUpperCase(),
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
        ...items.map((item) {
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
        }),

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
                  '${items.fold<int>(0, (sum, item) => sum + (item.quantity ?? 0).toInt())}',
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
                  subTotal, // Passed from parent to avoid recalculation if string format differs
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
      ],
    );
  }
}
