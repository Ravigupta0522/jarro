import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_common_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoices_response.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as user_invoice;
import 'package:vfoods/features/jarro_user/user_invoice/user_invoice_preview_screen.dart';
import 'package:vfoods/core/models/response_model/restaurant/common_restaurent.dart';

class UserInvoiceScreen extends GetView<UserInvoiceController> {
  const UserInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.invoices.isEmpty) {
          return const Center(
              child: Text(AppStrings.noInvoiceFound, style: f16BoldBlack));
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

  Widget _buildInvoiceCard(InvoiceData invoice) {
    final id = invoice.invoiceId ?? '';
    final date = Helpers.format(invoice.invoiceDate, pattern: 'dd MMM yyyy');
    final amount = '₹${invoice.totalAmount ?? 0}';
    const status = 'Paid';
    final statusColor = OrderStatusX.statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () async {
          await controller.fetchInvoiceDetails(id);

          final details = controller.selectedInvoiceDetails.value ?? invoice;

          final userInvoiceDetailsResponse =
              user_invoice.UserInvoiceDetailsResponse(
            message: null,
            data: user_invoice.Data(
              invoiceId: details.invoiceId,
              orderId: details.orderId,
              invoiceDate: details.invoiceDate,
              customer: user_invoice.Customer(
                name: details.customerName,
                mobile: details.customerMobile,
              ),
              restaurant: CommonRestaurent(
                name: details.restaurantName,
                address: details.restaurantAddress,
              ),
              table: user_invoice.Table(
                tableNumber: details.tableNumber,
              ),
              items: details.items,
              charges: details.charges,
              payment: details.payment,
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
          title: Text('${AppStrings.invoiceId} $id', style: f16BoldBlack),
          subtitle: Text(
              '${AppStrings.date}: $date\n${AppStrings.paidAmount}: $amount'),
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
}
