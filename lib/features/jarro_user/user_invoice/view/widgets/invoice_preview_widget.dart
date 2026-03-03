import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/preview_sections/invoice_preview_charges_section.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/preview_sections/invoice_preview_footer.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/preview_sections/invoice_preview_header.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/preview_sections/invoice_preview_items_table.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/preview_sections/invoice_preview_meta_row.dart';

class InvoicePreviewWidget extends StatelessWidget {
  final invoice_model.Data invoice;

  const InvoicePreviewWidget({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InvoicePreviewHeader(
              restaurantName:
                  invoice.restaurant?.name ?? AppStrings.defaultRestaurantName,
              restaurantAddress: invoice.restaurant?.address ?? '',
              restaurantPhone: invoice.restaurant?.phone ?? '',
            ),
            InvoicePreviewMetaRow(invoice: invoice),
            InvoicePreviewItemsTable(items: invoice.items ?? []),
            InvoicePreviewChargesSection(charges: invoice.charges),
            InvoicePreviewFooter(invoice: invoice),
          ],
        ),
      ),
    );
  }
}
