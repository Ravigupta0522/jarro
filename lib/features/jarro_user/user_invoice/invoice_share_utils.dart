import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart';

Future<Uint8List> generateInvoicePdf(
    UserInvoiceDetailsResponse invoiceResponse) async {
  final invoice = invoiceResponse.data;
  final pdf = pw.Document();
  String formatAmount(num? value) {
    if (value == null) return '0.00';
    return value.toStringAsFixed(2);
  }

  pdf.addPage(
    pw.Page(
      pageFormat: const PdfPageFormat(80 * 2.83, double.infinity, marginAll: 8),
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    invoice?.restaurant?.name ?? '',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                        fontSize: 12, fontWeight: pw.FontWeight.bold),
                  ),
                  if ((invoice?.restaurant?.address ?? '').isNotEmpty)
                    pw.Text(
                      (invoice?.restaurant?.address ?? '')
                          .replaceAll('\n', ' '),
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                ],
              ),
            ),
            pw.Divider(),
            pw.Text('Invoice ID: \t${invoice?.invoiceId ?? ''}',
                style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 5),
            pw.Text('Customer: \t${invoice?.customer?.name ?? ''}',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text('Mobile: \t${invoice?.customer?.mobile ?? ''}',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text(
                'Date: \t${Helpers.format(invoice?.invoiceDate, pattern: "dd-MM-yyyy")}',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Divider(),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Expanded(
                  flex: 2,
                  child: pw.Text('No.',
                      style: pw.TextStyle(
                          fontStyle: pw.FontStyle.italic,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 8)),
                ),
                pw.Expanded(
                  flex: 8,
                  child: pw.Text('Item',
                      style: pw.TextStyle(
                          fontStyle: pw.FontStyle.italic,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 8)),
                ),
                pw.Expanded(
                  flex: 3,
                  child: pw.Text('Qty.',
                      style: pw.TextStyle(
                          fontStyle: pw.FontStyle.italic,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 8),
                      textAlign: pw.TextAlign.right),
                ),
                pw.Expanded(
                  flex: 3,
                  child: pw.Text('Price',
                      style: pw.TextStyle(
                          fontStyle: pw.FontStyle.italic,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 8),
                      textAlign: pw.TextAlign.right),
                ),
                pw.Expanded(
                  flex: 3,
                  child: pw.Text('Amount',
                      style: pw.TextStyle(
                          fontStyle: pw.FontStyle.italic,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 8),
                      textAlign: pw.TextAlign.right),
                ),
              ],
            ),
            pw.Container(
                margin: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Divider(thickness: 1)),
            ...List<pw.Widget>.from(
                (invoice?.items ?? []).asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              return pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Expanded(
                      flex: 1,
                      child: pw.Text('${idx + 1}',
                          style: const pw.TextStyle(fontSize: 10))),
                  pw.Expanded(
                      flex: 8,
                      child: pw.Text(item.name ?? '',
                          style: const pw.TextStyle(fontSize: 10))),
                  pw.Expanded(
                      flex: 3,
                      child: pw.Text('${item.quantity ?? 0}',
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right)),
                  pw.Expanded(
                      flex: 3,
                      child: pw.Text(formatAmount(item.priceAtOrderTime),
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right)),
                  pw.Expanded(
                      flex: 3,
                      child: pw.Text(formatAmount(item.total),
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right)),
                ],
              );
            }).toList()),
            pw.Container(
                margin: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Divider(thickness: 1)),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 10)),
                pw.Text(formatAmount(invoice?.charges?.subTotal),
                    style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            if (invoice?.charges?.taxes != null)
              ...List<pw.Widget>.from(invoice!.charges!.taxes!
                  .map((tax) => pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('${tax.name} (${tax.percentage}%)',
                              style: const pw.TextStyle(fontSize: 10)),
                          pw.Text(formatAmount(tax.amount),
                              style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ))
                  .toList()),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Service Charge:',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text(formatAmount(invoice?.charges?.serviceCharge),
                    style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Table Charge:',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text(formatAmount(invoice?.charges?.tableCharge),
                    style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Discount:', style: const pw.TextStyle(fontSize: 10)),
                pw.Text(formatAmount(invoice?.charges?.discount),
                    style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Grand Total:',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 10)),
                pw.Text(formatAmount(invoice?.charges?.grandTotal),
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 10)),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Text(
                'Payment: ${invoice?.payment?.method ?? ''} - ${invoice?.payment?.status ?? ''}',
                style: const pw.TextStyle(fontSize: 10)),
          ],
        );
      },
    ),
  );
  return pdf.save();
}

Future<void> shareInvoicePdf(UserInvoiceDetailsResponse invoiceResponse) async {
  final pdfBytes = await generateInvoicePdf(invoiceResponse);
  await Printing.sharePdf(bytes: pdfBytes, filename: 'invoice.pdf');
}
