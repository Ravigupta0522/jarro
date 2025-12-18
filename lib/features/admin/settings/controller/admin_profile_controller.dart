import 'package:dio/dio.dart' as dio;

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/settings/payment_gst_response.dart';

class AdminProfileController extends GetxController {
  final apiService = DioClient().apiService;

  final TextEditingController gstNumberCtrl = TextEditingController();
  final TextEditingController gstPercentageCtrl = TextEditingController();
  final TextEditingController upiIdCtrl = TextEditingController();

  final RxList<String> existingQrUrls = <String>[].obs;
  final RxList<PlatformFile> selectedQrImages = <PlatformFile>[].obs;
  final RxList<PlatformFile> selectedLogo = <PlatformFile>[].obs;
  final RxList<GstUpiQrConfig> paymentGSTList = <GstUpiQrConfig>[].obs;

  @override
  void onReady() {
    super.onReady();
    getPaymentGST();
  }

  Future<void> getPaymentGST() async {
    try {
      Helpers.showLoading();
      var res = await apiService.getPaymentGST();
      if (res.settings != null) {
        paymentGSTList.clear();
        paymentGSTList.add(res.settings!);
        upiIdCtrl.text = res.settings!.upiId ?? '';
        gstNumberCtrl.text = res.settings!.gstNumber ?? '';
        gstPercentageCtrl.text = res.settings!.cgstPercentage?.toString() ?? '';
        if (res.settings!.upiQrCodeUrl != null &&
            res.settings!.upiQrCodeUrl!.isNotEmpty) {
          existingQrUrls.clear();
          existingQrUrls.add(res.settings!.upiQrCodeUrl!);
        }
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      Helpers.dismissLoadingWidget();
    }
  }

  Future<void> createPaymentGST() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      dio.MultipartFile? qrMultipartFile;

      if (selectedQrImages.isNotEmpty) {
        final qrImage = selectedQrImages.first;

        // For web platform, use bytes
        if (kIsWeb && qrImage.bytes != null) {
          qrMultipartFile = dio.MultipartFile.fromBytes(
            qrImage.bytes!,
            filename: qrImage.name,
          );
        }
        // For mobile/desktop platforms, use file path
        else if (qrImage.path != null) {
          qrMultipartFile = await dio.MultipartFile.fromFile(
            qrImage.path!,
            filename: qrImage.name,
          );
        }
      }

      final res = await apiService.paymentGST(
        upiIdCtrl.text.trim(),
        gstNumberCtrl.text.trim(),
        int.tryParse(gstPercentageCtrl.text.trim()) ?? 0,
        int.tryParse(gstPercentageCtrl.text.trim()) ?? 0,
        qrMultipartFile != null ? [qrMultipartFile] : null,
      );

      if (res.settings != null) {
        paymentGSTList.clear();
        paymentGSTList.add(res.settings!);

        // Update text fields and image after successful save
        upiIdCtrl.text = res.settings!.upiId ?? '';
        gstNumberCtrl.text = res.settings!.gstNumber ?? '';
        gstPercentageCtrl.text = res.settings!.cgstPercentage?.toString() ?? '';

        // Update existing QR image URL and clear selected images
        if (res.settings!.upiQrCodeUrl != null &&
            res.settings!.upiQrCodeUrl!.isNotEmpty) {
          existingQrUrls.clear();
          existingQrUrls.add(res.settings!.upiQrCodeUrl!);
          selectedQrImages.clear();
        }
      }

      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully);
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }
}
