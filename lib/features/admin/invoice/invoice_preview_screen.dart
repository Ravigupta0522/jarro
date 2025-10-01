import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

String _formatAmount(num? value) {
  if (value == null) return '0.00';
  return value.toStringAsFixed(2);
}

class InvoicePreviewScreen extends StatefulWidget {
  final CreateInvoicesResponse invoiceResponse;
  const InvoicePreviewScreen({super.key, required this.invoiceResponse});

  @override
  State<InvoicePreviewScreen> createState() => _InvoicePreviewScreenState();
}

class _InvoicePreviewScreenState extends State<InvoicePreviewScreen> {
  AuthController authController = Get.find<AuthController>();
  late Future<Uint8List> pdfFuture;

  @override
  void initState() {
    super.initState();
    pdfFuture = _generatePdf(widget.invoiceResponse.invoice);
  }

  Future<Uint8List> _generatePdf(Invoice? invoice) async {
    final pdf = pw.Document();
    if (invoice == null) return pdf.save();

    pdf.addPage(
      pw.Page(
        pageFormat:
            const PdfPageFormat(80 * 2.83, double.infinity, marginAll: 8),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  authController.user.value?.username
                          ?.capitalizeFirstLetter() ??
                      '',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Divider(),
              pw.Text('Invoice ID: \t${invoice.id ?? ''}',
                  style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 5),
              pw.Text(
                  'Customer: \t${invoice.user?.name?.capitalizeFirstLetter() ?? ''}',
                  style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Mobile: \t${invoice.user?.mobile ?? ''}',
                  style: const pw.TextStyle(fontSize: 10)),
              pw.Text(
                  'Date: \t${Helpers.format(DateTime.now(), pattern: "dd-MM-yyyy")}',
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
                child: pw.Divider(thickness: 1),
              ),
              ...((invoice.items ?? []).asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                return pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text('${idx + 1}',
                          style: const pw.TextStyle(fontSize: 10)),
                    ),
                    pw.Expanded(
                      flex: 8,
                      child: pw.Text(item.name ?? '',
                          style: const pw.TextStyle(fontSize: 10)),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text('${item.quantity ?? 0}',
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(_formatAmount(item.priceAtOrderTime),
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(_formatAmount(item.total),
                          style: const pw.TextStyle(fontSize: 10),
                          textAlign: pw.TextAlign.right),
                    ),
                  ],
                );
              })),
              pw.Container(
                margin: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Divider(thickness: 1),
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(_formatAmount(invoice.charges?.subTotal),
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              ...?invoice.charges?.taxes?.map((tax) => pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('${tax.name} (${tax.percentage}%)',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text(_formatAmount(tax.amount),
                          style: const pw.TextStyle(fontSize: 10)),
                    ],
                  )),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Service Charge:',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(_formatAmount(invoice.charges?.serviceCharge),
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Table Charge:',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(_formatAmount(invoice.charges?.tableCharge),
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Discount:', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(_formatAmount(invoice.charges?.discount),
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
                  pw.Text(_formatAmount(invoice.charges?.grandTotal),
                      style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, fontSize: 10)),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                  'Payment: ${invoice.payment?.method?.capitalizeFirstLetter() ?? ''} - ${invoice.payment?.status?.capitalizeFirstLetter() ?? ''}',
                  style: const pw.TextStyle(fontSize: 10)),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: FutureBuilder<Uint8List>(
        future: pdfFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final pdfData = snapshot.data!;
          final width = MediaQuery.of(context).size.width;
          final isDesktop = width > 600;
          final preview = PdfPreview(
            build: (format) async => pdfData,
            canChangePageFormat: false,
            canChangeOrientation: false,
            allowPrinting: true,
            allowSharing: true,
          );
          if (isDesktop) {
            return Center(
              child: Container(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                  minWidth: 320,
                  maxHeight: 700,
                ),
                margin: const EdgeInsets.only(top: 48, bottom: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 600,
                  child: preview,
                ),
              ),
            );
          } else {
            return preview;
          }
        },
      ),
    );
  }
}
