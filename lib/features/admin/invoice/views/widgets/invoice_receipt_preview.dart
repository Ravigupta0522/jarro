import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/receipt_footer_section.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/receipt_header.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/receipt_info.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/receipt_items_table.dart';

class InvoiceReceiptPreview extends StatelessWidget {
  final Invoice? invoice;

  const InvoiceReceiptPreview({super.key, this.invoice});

  @override
  Widget build(BuildContext context) {
    if (invoice == null) {
      return const Center(child: Text(AppStrings.noInvoiceFound));
    }

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const ReceiptHeader(),
            ReceiptInfo(invoice: invoice!),
            ReceiptItemsTable(invoice: invoice!),
            ReceiptFooterSection(invoice: invoice!),
          ],
        ),
      ),
    );
  }
}
