import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoices_response.dart';

class UserInvoiceController extends GetxController {
  final userNameController = TextEditingController();
  final userMobileController = TextEditingController();
  final apiService = DioClient().apiService;
  final invoices = <InvoiceData>[].obs;
  final selectedInvoiceDetails = Rxn<InvoiceData>();
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final mobile = StorageService().userMobile;
    if (mobile != null) {
      fetchInvoices(mobile);
    }
  }

  Future<void> fetchInvoices(String mobile) async {
    try {
      loading.value = true;
      final response = await apiService.getUserInvoices(mobile: mobile);
      invoices.assignAll(response.data ?? []);
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }

  Future<void> fetchInvoiceDetails(String invoiceId) async {
    try {
      loading.value = true;
      final response = await apiService.getUserInvoicesDetails(invoiceId);
      if (response.data != null) {
        selectedInvoiceDetails.value = InvoiceData(
          invoiceId: response.data!.invoiceId,
          orderId: response.data!.orderId,
          invoiceDate: response.data!.invoiceDate,
          customerName: response.data!.customer?.name,
          customerMobile: response.data!.customer?.mobile,
          restaurantName: response.data!.restaurant?.name,
          restaurantAddress: response.data!.restaurant?.address,
          tableNumber: response.data!.table?.tableNumber,
          items: response.data!.items,
          charges: response.data!.charges,
          payment: response.data!.payment,
          totalAmount: response.data!.charges?.grandTotal,
        );
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }
}
