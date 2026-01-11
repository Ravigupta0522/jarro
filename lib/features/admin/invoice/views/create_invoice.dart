import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/create_invoice_button.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/create_invoice_charges.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/create_invoice_header.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/create_invoice_items.dart';

class CreateInvoiceScreen extends GetView<AdminInvoiceController> {
  const CreateInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: ListView(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: invoiceBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget invoiceBody() {
    return Obx(
      () => AbsorbPointer(
        absorbing: controller.loading.value,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            headerRow(),
            verticalSpace10,
            const CreateInvoiceHeader(),
            verticalSpace10,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  flex: 3,
                  child: CreateInvoiceItems(),
                ),
                horizontalSpace20,
                const Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      CreateInvoiceCharges(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Row headerRow() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tax Invoice',
          style: f22SemiboldPrimary,
        ),
        CreateInvoiceButton(),
      ],
    );
  }
}
