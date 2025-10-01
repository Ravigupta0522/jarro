import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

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
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
              ),
              pw.Divider(),
              pw.Text('Invoice ID: \t${invoice.id ?? ''}',
                  style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 5),
              pw.Text('Customer: \t${invoice.user?.name ?? ''}'),
              pw.Text('Mobile: \t${invoice.user?.mobile ?? ''}'),
              pw.Text(
                  'Date: \t${DateTime.now().toLocal().toString().split(' ')[0]}'),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                      child: pw.Text('Name',
                          style: pw.TextStyle(
                              fontSize: 10, fontWeight: pw.FontWeight.bold))),
                  pw.SizedBox(width: 4),
                  pw.Text('Qty',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(width: 8),
                  pw.Text('Price',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(width: 8),
                  pw.Text('Total',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 5),
              ...?invoice.items?.map((item) => pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                          child: pw.Text(item.name ?? '',
                              style: const pw.TextStyle(fontSize: 10))),
                      pw.SizedBox(width: 4),
                      pw.Text('x${item.quantity}',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(width: 8),
                      pw.Text('${item.priceAtOrderTime}',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(width: 8),
                      pw.Text('${item.total}',
                          style: const pw.TextStyle(fontSize: 10)),
                    ],
                  )),
              pw.Divider(),
              pw.Text('Subtotal: \t${invoice.charges?.subTotal ?? 0}'),
              ...?invoice.charges?.taxes?.map((tax) => pw.Text(
                  '${tax.name} (${tax.percentage}%): \t${tax.amount ?? 0}')),
              pw.Text(
                  'Service Charge: \t${invoice.charges?.serviceCharge ?? 0}'),
              pw.Text('Table Charge: \t${invoice.charges?.tableCharge ?? 0}'),
              pw.Text('Discount: \t${invoice.charges?.discount ?? 0}'),
              pw.Divider(),
              pw.Text('Grand Total: \t${invoice.charges?.grandTotal ?? 0}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Text(
                  'Payment: ${invoice.payment?.method?.capitalizeFirstLetter() ?? ''} - ${invoice.payment?.status?.capitalizeFirstLetter() ?? ''}'),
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
          return Column(
            children: [
              Expanded(
                child: PdfPreview(
                  build: (format) async => pdfData,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  allowPrinting: true,
                  allowSharing: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
