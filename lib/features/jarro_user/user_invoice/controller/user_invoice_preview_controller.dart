import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/core/services/web_share_service.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_pdf_generator.dart';

class UserInvoicePreviewController extends GetxController {
  final invoice_model.UserInvoiceDetailsResponse invoiceResponse;

  UserInvoicePreviewController({required this.invoiceResponse});

  invoice_model.Data? get invoice => invoiceResponse.data;

  // Helper to generate PDF with loading indicator
  Future<Uint8List?> _generatePdfWithLoading() async {
    if (invoice == null) return null;

    try {
      // Show loading dialog
      Get.dialog(
        Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppStrings.generatingPdf.tr),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Generate PDF
      final pdfData = await InvoicePdfGenerator.generate(invoice!);

      // Close loading dialog
      Get.back();

      return pdfData;
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Helpers.showSnackBar('${AppStrings.failedToGeneratePdf.tr}$e');
      return null;
    }
  }

  Future<void> onPrint() async {
    final pdfData = await _generatePdfWithLoading();
    if (pdfData != null) {
      await Printing.layoutPdf(
        onLayout: (format) async => pdfData,
      );
    }
  }

  Future<void> onShare() async {
    final pdfData = await _generatePdfWithLoading();
    if (pdfData != null) {
      final filename =
          '${AppStrings.invoiceFilenamePrefix.tr}${invoice?.invoiceId ?? AppStrings.receipt.tr}.pdf';
      final isMobile = Helpers.isMobile;

      if (kIsWeb) {
        if (isMobile) {
          // Mobile Web: Share using Web Share API
          final success = await WebShareService.sharePdf(
            bytes: pdfData,
            filename: filename,
          );
          if (!success) {
            Helpers.showSnackBar(AppStrings.failedToShareInvoice.tr);
          }
        } else {
          // Desktop Web: Download
          await _handleWebDownload(pdfData, filename);
        }
      } else {
        // Native apps: Use printing package for share
        await Printing.sharePdf(
          bytes: pdfData,
          filename: filename,
        );
      }
    }
  }

  Future<void> onDownload() async {
    final pdfData = await _generatePdfWithLoading();
    if (pdfData != null) {
      final filename =
          '${AppStrings.invoiceFilenamePrefix.tr}${invoice?.invoiceId ?? AppStrings.receipt.tr}.pdf';
      final isMobile = Helpers.isMobile;

      if (kIsWeb) {
        await _handleWebDownload(pdfData, filename);
      } else {
        // Native apps: Use printing package for share (Printing package doesn't have direct download but share works for saving)
        // Or specific download logic if needed. Usually share is enough on mobile to "Save to Files".
        await Printing.sharePdf(
          bytes: pdfData,
          filename: filename,
        );
        if (!isMobile) {
          Helpers.showSnackBar(AppStrings.invoiceDownloaded.tr);
        }
      }
    }
  }

  Future<void> _handleWebDownload(Uint8List pdfData, String filename) async {
    // Show loading while download happens
    Get.dialog(
      Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(AppStrings.downloading.tr),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    // Small delay to show loading
    await Future.delayed(const Duration(milliseconds: 300));

    WebShareService.downloadPdf(
      bytes: pdfData,
      filename: filename,
    );

    // Close loading dialog
    Get.back();

    Helpers.showSnackBar(AppStrings.invoiceDownloaded.tr);
  }
}
