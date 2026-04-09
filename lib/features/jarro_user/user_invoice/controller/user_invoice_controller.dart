import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoices_response.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as user_invoice;
import 'package:vfoods/core/models/response_model/restaurant/common_restaurent.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user_invoice/user_invoice_preview_screen.dart';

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
    final syncController = Get.find<SyncController>();
    try {
      loading.value = true;

      // 1. Try loading from local database first
      final localData = await LocalDatabaseService.instance.getUserInvoices(mobile);
      if (localData != null) {
        final res = UserInvoicesResponse.fromJson(localData);
        invoices.assignAll(res.data ?? []);
        syncController.setStatus(SyncStatus.partiallySynced);
        loading.value = false;
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getUserInvoices(mobile: mobile);
        invoices.assignAll(response.data ?? []);

        // 3. Save to local database
        await LocalDatabaseService.instance.saveUserInvoices(response.toJson(), mobile);
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }

  Future<void> fetchInvoiceDetails(String invoiceId) async {
    final syncController = Get.find<SyncController>();
    try {
      loading.value = true;

      // 1. Try loading from local database first
      final localData = await LocalDatabaseService.instance.getInvoiceDetails(invoiceId);
      if (localData != null) {
        final res = user_invoice.UserInvoiceDetailsResponse.fromJson(localData);
        _handleInvoiceDetailsResponse(res);
        syncController.setStatus(SyncStatus.partiallySynced);
        loading.value = false;
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getUserInvoicesDetails(invoiceId);
        _handleInvoiceDetailsResponse(response);

        // 3. Save to local database
        await LocalDatabaseService.instance.saveInvoiceDetails(response.toJson(), invoiceId);
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }

  void _handleInvoiceDetailsResponse(user_invoice.UserInvoiceDetailsResponse response) {
    if (response.data != null) {
      selectedInvoiceDetails.value = InvoiceData(
        invoiceId: response.data!.invoiceId,
        orderId: response.data!.orderId,
        invoiceDate: response.data!.invoiceDate,
        customerName: response.data!.customer?.name,
        customerMobile: response.data!.customer?.mobile,
        restaurantName: response.data!.restaurant?.name,
        restaurantAddress: response.data!.restaurant?.address,
        restaurantLogo: response.data!.restaurant?.logoUrl,
        tableNumber: response.data!.table?.tableNumber,
        items: response.data!.items,
        charges: response.data!.charges,
        payment: response.data!.payment,
        totalAmount: response.data!.charges?.grandTotal,
      );
    }
  }

  // ============ DATA FORMATTING METHODS ============

  /// Format invoice date to display format (dd MMM yyyy)
  String formatInvoiceDate(String? dateTime) {
    if (dateTime == null) return '';
    return Helpers.format(dateTime, pattern: 'dd MMM yyyy');
  }

  /// Format invoice time to display format (hh:mm a)
  String formatInvoiceTime(String? dateTime) {
    if (dateTime == null) return '';
    return Helpers.format(dateTime, pattern: 'hh:mm a');
  }

  /// Format amount with currency symbol
  String formatAmount(double? amount) {
    if (amount == null) return '₹0';
    return '₹$amount';
  }

  /// Get status color based on status text
  Color getStatusColor(String status) {
    return OrderStatusX.statusColor(status);
  }

  // ============ RESTAURANT LOGO LOGIC ============

  /// Build complete restaurant logo URL with base URL if needed
  String? buildRestaurantLogoUrl() {
    try {
      final userOrderController = Get.find<UserOrderController>();
      final restaurant =
          userOrderController.qrInfoResponse.value?.table?.restaurant;
      var logoUrl = restaurant?.logoUrl;

      // Add base URL if logo URL is relative
      if (logoUrl != null &&
          logoUrl.isNotEmpty &&
          !logoUrl.startsWith('http')) {
        logoUrl = '${AppConstants.baseUrl}/$logoUrl';
      }

      return logoUrl;
    } catch (e) {
      // UserOrderController not found
      return null;
    }
  }

  /// Get first letter of restaurant name for fallback display
  String getRestaurantInitial(String? restaurantName) {
    if (restaurantName == null || restaurantName.isEmpty) return 'R';
    return restaurantName[0].toUpperCase();
  }

  // ============ NAVIGATION LOGIC ============

  /// Handle invoice card tap - fetch details and navigate to preview
  Future<void> onInvoiceCardTap(InvoiceData invoice) async {
    final id = invoice.invoiceId ?? '';

    // Fetch detailed invoice data
    await fetchInvoiceDetails(id);

    // Use fetched details or fallback to invoice list data
    final details = selectedInvoiceDetails.value ?? invoice;

    // Build UserInvoiceDetailsResponse for preview screen
    final userInvoiceDetailsResponse = user_invoice.UserInvoiceDetailsResponse(
      message: null,
      data: user_invoice.Data(
        invoiceId: details.invoiceId,
        orderId: details.orderId,
        invoiceDate: details.invoiceDate,
        customer: user_invoice.Customer(
          name: details.customerName,
          mobile: details.customerMobile,
        ),
        restaurant: CommonRestaurant(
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

    // Navigate to preview screen
    await Navigator.of(Get.context!).push(
      MaterialPageRoute(
        builder: (_) => UserInvoicePreviewScreen(
          invoiceResponse: userInvoiceDetailsResponse,
        ),
      ),
    );
  }
}
