import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_preview_controller.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_desktop_layout.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_empty_state.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/invoice_mobile_layout.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_common_appbar.dart';

class UserInvoicePreviewScreen extends StatelessWidget {
  final invoice_model.UserInvoiceDetailsResponse invoiceResponse;

  const UserInvoicePreviewScreen({super.key, required this.invoiceResponse});

  @override
  Widget build(BuildContext context) {
    if (invoiceResponse.data == null) {
      return AppScaffold(
        appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
        body: const InvoiceEmptyState(),
      );
    }

    return GetBuilder<UserInvoicePreviewController>(
      init: UserInvoicePreviewController(invoiceResponse: invoiceResponse),
      builder: (controller) {
        return AppScaffold(
          backgroundColor: AppColors.white,
          appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
          body: LayoutBuilder(
            builder: (context, constraints) {
              if (Helpers.isDesktop && constraints.maxWidth > 900) {
                return InvoiceDesktopLayout(invoice: invoiceResponse.data!);
              }
              return InvoiceMobileLayout(invoice: invoiceResponse.data!);
            },
          ),
        );
      },
    );
  }
}
