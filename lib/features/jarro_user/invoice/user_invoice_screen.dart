import 'package:vfoods/features/jarro_user/invoice/controller/user_invoice_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_common_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoices_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as user_invoice;
import 'package:vfoods/features/jarro_user/invoice/user_invoice_preview_screen.dart';

class UserInvoiceScreen extends GetView<UserInvoiceController> {
  const UserInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UserCommonAppBar(title: "My Invoices"),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.invoices.isEmpty) {
          return const Center(child: Text('No invoices found'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.invoices.length,
          itemBuilder: (context, index) {
            final invoice = controller.invoices[index];
            return _buildInvoiceCard(invoice);
          },
        );
      }),
    );
  }

  /// Creates an invoice card widget
  Widget _buildInvoiceCard(InvoiceData invoice) {
    final id = invoice.invoiceId ?? '';
    final date = Helpers.format(invoice.invoiceDate, pattern: 'dd MMM yyyy');
    final amount = '₹${invoice.totalAmount ?? 0}';
    const status = 'Paid';
    final statusColor = Helpers.statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () async {
          // Fetch full invoice details before preview, but do not replace the invoice list
          final controller = Get.find<UserInvoiceController>();
          await controller.fetchInvoiceDetails(id);
          // Get the details from the API response (controller.invoices will have only one, so use that)
          final invoiceDetails = controller.invoices.isNotEmpty
              ? controller.invoices.first
              : invoice;
          // Create a UserInvoiceDetailsResponse from invoiceDetails
          final userInvoiceDetailsResponse =
              user_invoice.UserInvoiceDetailsResponse(
            message: null,
            data: user_invoice.Data(
              invoiceId: invoiceDetails.invoiceId,
              orderId: invoiceDetails.orderId,
              invoiceDate: invoiceDetails.invoiceDate,
              customer: user_invoice.Customer(
                name: invoiceDetails.customerName,
                mobile: invoiceDetails.customerMobile,
              ),
              restaurant: user_invoice.Restaurant(
                name: invoiceDetails.restaurantName,
              ),
              table: user_invoice.Table(
                tableNumber: invoiceDetails.tableNumber,
              ),
              items: invoiceDetails.items,
              charges: invoiceDetails.charges,
              payment: invoiceDetails.payment,
            ),
          );
          await Navigator.of(Get.context!).push(
            MaterialPageRoute(
              builder: (_) => UserInvoicePreviewScreen(
                invoiceResponse: userInvoiceDetailsResponse,
              ),
            ),
          );
        },
        child: ListTile(
          leading: const Icon(Icons.receipt_long, color: AppColors.primary),
          title: Text('Invoice $id', style: f16BoldBlack),
          subtitle: Text('Date: $date\nAmount: $amount'),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Maps user invoice data to admin invoice response for preview
  CreateInvoicesResponse _mapUserInvoiceToAdmin(InvoiceData invoice) {
    return CreateInvoicesResponse(
      invoice: Invoice(
        id: invoice.invoiceId,
        user: User(
          name: invoice.customerName,
          mobile: invoice.customerMobile,
        ),
        items: invoice.items
            ?.map((item) => Item(
                  name: item.name,
                  quantity: item.quantity,
                  priceAtOrderTime: item.priceAtOrderTime,
                  total: item.total,
                ))
            .toList(),
        charges: invoice.charges == null
            ? null
            : Charges(
                grandTotal: invoice.charges?.grandTotal?.toDouble(),
                subTotal: invoice.charges?.subTotal,
                serviceCharge: invoice.charges?.serviceCharge,
                tableCharge: invoice.charges?.tableCharge,
                discount: invoice.charges?.discount,
                taxes: invoice.charges?.taxes == null
                    ? null
                    : invoice.charges!.taxes!
                        .map((tax) => Tax(
                              name: tax is Map
                                  ? tax['name']
                                  : (tax as dynamic).name,
                              percentage: tax is Map
                                  ? tax['percentage']
                                  : (tax as dynamic).percentage,
                              amount: tax is Map
                                  ? (tax['amount'] is int
                                      ? (tax['amount'] as int).toDouble()
                                      : tax['amount'])
                                  : (tax as dynamic).amount,
                            ))
                        .toList(),
              ),
        payment: invoice.payment == null
            ? null
            : Payment(
                method: invoice.payment?.method,
                status: invoice.payment?.status,
              ),
        createdAt: invoice.invoiceDate,
        restaurantId: invoice.restaurantName,
      ),
    );
  }
}
