import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/invoice/create_invoice_req.dart';

import '../../../core/models/response_model/admin_order/create_invoice_response.dart';

class InvoiceController extends GetxController {
  final apiService = DioClient().apiService;

  RxBool loading = false.obs;
  RxList<CreateInvoicesResponse> invoices = <CreateInvoicesResponse>[].obs;

  // form controllers
  TextEditingController userNameCtrl = TextEditingController();
  TextEditingController userMobileCtrl = TextEditingController();

  // 🔹 create invoice
  Future<void> createInvoice(CreateInvoicesRequest request) async {
    try {
      loading(true);
      var res = await apiService.createInvoice(request);
      invoices.add(res);
      Helpers.showSnackBar("Invoice created successfully ✅");
      Get.back();
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  // 🔹 get invoices (optional)
  Future<void> getInvoices() async {
    try {
      loading(true);
      var res = await apiService.getInvoices(
        userName: userNameCtrl.text.trim(),
        userMobile: userMobileCtrl.text.trim(),
      );
      invoices.assignAll(res.data!
          .map((e) => CreateInvoicesResponse.fromJson(e.toJson()))
          .toList());
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  void resetForm() {
    userNameCtrl.clear();
    userMobileCtrl.clear();
  }
}
