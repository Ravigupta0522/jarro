import 'package:dio/dio.dart' as dio;
import 'package:image_picker/image_picker.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/services/qr_code_service.dart';

class UserPaymentController extends GetxController {
  final orderHistoryController = Get.find<OrderHistoryController>();
  final userOrderController = Get.find<UserOrderController>();
  final apiService = DioClient().apiService;
  final ImagePicker _picker = ImagePicker();

  RxBool isProcessing = false.obs;
  RxBool isSubmitting = false.obs;
  Rx<double> totalAmount = 0.0.obs;
  final GlobalKey qrKey = GlobalKey();
  final GlobalKey shareableQrKey = GlobalKey();

  // Payment submission fields
  Rxn<XFile> selectedScreenshot = Rxn<XFile>();
  TextEditingController commentsController = TextEditingController();
  RxString paymentVerificationStatus =
      'initial'.obs; // 'initial', 'pending', 'verified', 'rejected'

  @override
  void onInit() {
    super.onInit();
    _loadPaymentStatus();

    // Listen to order history changes and recalculate total
    ever(orderHistoryController.orderHistory, (_) {
      _calculateTotalAmount();
    });
  }

  @override
  void onReady() {
    super.onReady();
    // Calculate total after controller is ready and order history is loaded
    _calculateTotalAmount();
  }

  /// Load saved payment status from storage
  void _loadPaymentStatus() {
    final storage = GetStorage();
    final savedStatus = storage.read('payment_verification_status');
    if (savedStatus != null) {
      paymentVerificationStatus.value = savedStatus;
    }
  }

  /// Save payment status to storage
  void _savePaymentStatus(String status) {
    final storage = GetStorage();
    storage.write('payment_verification_status', status);
    paymentVerificationStatus.value = status;
  }

  @override
  void onClose() {
    commentsController.dispose();
    super.onClose();
  }

  /// Clear payment status from storage
  void clearPaymentStatus() {
    final storage = GetStorage();
    storage.remove('payment_verification_status');
    paymentVerificationStatus.value = 'initial';
  }

  /// Calculate total amount from order history
  void _calculateTotalAmount() {
    if (orderHistoryController.orderHistory.isNotEmpty) {
      // Sum all pending/active orders (pending, preparing, ready)
      double total = 0.0;
      int orderCount = 0;

      if (kDebugMode) {
        print(
            "💰 Calculating payment total from ${orderHistoryController.orderHistory.length} orders");
      }

      for (var order in orderHistoryController.orderHistory) {
        // Include orders that are:
        // 1. Pending, preparing, or ready (active orders)
        // 2. Delivered but not yet paid
        bool shouldInclude = false;

        if (order.status == OrderStatus.pending ||
            order.status == OrderStatus.preparing ||
            order.status == OrderStatus.ready) {
          shouldInclude = true;
        } else if (order.status == OrderStatus.delivered) {
          // Include delivered orders that haven't been paid
          final paymentStatus = order.payment?.status?.toLowerCase();
          if (paymentStatus == null ||
              paymentStatus == 'pending' ||
              paymentStatus == 'unpaid' ||
              paymentStatus == '') {
            shouldInclude = true;
          }
        }

        if (shouldInclude) {
          // Use grandTotal if available, otherwise calculate from items
          double orderTotal = order.charges?.grandTotal ?? 0.0;

          // Fallback: If grandTotal is 0 or null, calculate from items
          if (orderTotal == 0.0 &&
              order.items != null &&
              order.items!.isNotEmpty) {
            if (kDebugMode) {
              print(
                  "⚠️ Order ${order.orderNumber} has grandTotal=0, calculating from items");
            }
            for (var item in order.items!) {
              final itemPrice = item.priceAtOrderTime ?? 0.0;
              final itemQuantity = item.quantity ?? 0;
              orderTotal += (itemPrice * itemQuantity);
              if (kDebugMode) {
                print(
                    "   Item: price=$itemPrice, qty=$itemQuantity, subtotal=${itemPrice * itemQuantity}");
              }
            }
          }

          if (kDebugMode) {
            print(
                "✅ Order ${order.orderNumber} (${order.status?.label}, payment: ${order.payment?.status}): ₹$orderTotal");
          }
          total += orderTotal;
          orderCount++;
        } else {
          if (kDebugMode) {
            print(
                "⏭️ Skipping Order ${order.orderNumber} (${order.status?.label}, payment: ${order.payment?.status})");
          }
        }
      }

      if (kDebugMode) {
        print("💰 Total payment amount: ₹$total (from $orderCount orders)");
      }
      totalAmount.value = total;
    } else {
      if (kDebugMode) {
        print("⚠️ No orders in history, checking socket order");
      }
      // Fallback: Use socket order if order history is empty
      final socketOrder = UserSocketService.instance.currentOrder.value;
      if (socketOrder != null) {
        totalAmount.value = (socketOrder.amount ?? 0).toDouble();
        if (kDebugMode) {
          print("💰 Using socket order amount: ₹${totalAmount.value}");
        }
      } else {
        if (kDebugMode) {
          print("❌ No socket order available, total = ₹0");
        }
      }
    }
  }

  Future<Uint8List?> _captureQrImage() async {
    return await QrCodeService.captureWidget(shareableQrKey);
  }

  /// Download QR code
  Future<void> downloadQr() async {
    isProcessing.value = true;

    try {
      final imageBytes = await _captureQrImage();
      if (imageBytes == null) {
        Helpers.showSnackBar("Failed to capture QR code");
        return;
      }

      final success = await QrCodeService.downloadQrCode(imageBytes);

      if (success) {
        Helpers.showSnackBar("QR code saved successfully");
      } else {
        Helpers.showSnackBar("Failed to save QR code. Please try again.");
      }
    } catch (e) {
      Helpers.showSnackBar("Error: $e");
    } finally {
      isProcessing.value = false;
    }
  }

  /// Share QR code
  Future<void> shareQr() async {
    isProcessing.value = true;

    try {
      final imageBytes = await _captureQrImage();
      if (imageBytes == null) {
        Helpers.showSnackBar("Failed to capture QR code");
        return;
      }

      final success = await QrCodeService.shareQrCode(imageBytes);

      if (!success) {
        Helpers.showSnackBar("Failed to share QR code");
      }
    } catch (e) {
      Helpers.showSnackBar("Failed to share QR code");
    } finally {
      isProcessing.value = false;
    }
  }

  /// Pick screenshot from gallery
  Future<void> pickScreenshot() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        selectedScreenshot.value = image;
      }
    } catch (e) {
      Helpers.showSnackBar("Failed to pick image: $e");
    }
  }

  /// Take screenshot from camera
  Future<void> takeScreenshot() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        selectedScreenshot.value = image;
      }
    } catch (e) {
      Helpers.showSnackBar("Failed to capture image: $e");
    }
  }

  /// Remove selected screenshot
  void removeScreenshot() {
    selectedScreenshot.value = null;
  }

  /// Submit payment
  Future<void> submitPayment() async {
    final restaurantId =
        userOrderController.qrInfoResponse.value?.table?.restaurant?.id;
    final tableId = userOrderController.qrInfoResponse.value?.table?.id;

    if (restaurantId == null || tableId == null) {
      Helpers.showSnackBar("Restaurant or table information not found");
      return;
    }

    try {
      isSubmitting.value = true;

      // Prepare screenshot file
      final screenshotBytes = await selectedScreenshot.value!.readAsBytes();
      final screenshotFile = dio.MultipartFile.fromBytes(
        screenshotBytes,
        filename:
            'payment_screenshot_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      // Call API
      final response = await apiService.submitPayment(
        orderHistoryController.userName ?? StorageService().userFullName ?? "",
        orderHistoryController.userMobile ?? StorageService().userMobile ?? "",
        restaurantId,
        tableId,
        totalAmount.value.toString(),
        [screenshotFile],
        commentsController.text.trim().isEmpty
            ? null
            : commentsController.text.trim(),
      );

      if (response.success == true) {
        Helpers.showSnackBar("Payment submission send successfully");
        _savePaymentStatus('pending'); // Save to storage

        Get.close(1);

        selectedScreenshot.value = null;
        commentsController.clear();
      } else {
        Helpers.showSnackBar(
          response.message ?? "Failed to submit payment",
        );
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      isSubmitting.value = false;
    }
  }
}
