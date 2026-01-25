import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_button.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_charges.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_header.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_items.dart';

class CreateInvoiceScreen extends GetView<AdminInvoiceController> {
  const CreateInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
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
          );
        },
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
            verticalSpace15,
            const CreateInvoiceHeader(),
            verticalSpace10,
            Helpers.isMobile
                ? const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CreateInvoiceItems(),
                      SizedBox(height: 20),
                      CreateInvoiceCharges(),
                    ],
                  )
                : Row(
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

  Widget headerRow() {
    final authController = Get.find<AuthController>();
    final gstNumber = authController.paymentSettings.value?.gstNumber ?? '';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tax Invoice',
                style: f22SemiboldPrimary,
              ),
              if (gstNumber.isNotEmpty)
                Text(
                  'GSTIN: $gstNumber',
                  style: f14BoldGrey,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        horizontalSpace12,
        const CreateInvoiceButton(),
      ],
    );
  }
}
