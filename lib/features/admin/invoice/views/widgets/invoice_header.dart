import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class CreateInvoiceHeader extends GetView<AdminInvoiceController> {
  const CreateInvoiceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                readOnly: true,
                titleText: AppStrings.name,
                textEditingController: controller.userNameCtrl,
                hintText: 'Customer Name',
                isRequired: false,
              ),
            ),
            horizontalSpace15,
            Expanded(
              child: AppTextField(
                readOnly: true,
                titleText: AppStrings.mobile,
                textEditingController: controller.userMobileCtrl,
                hintText: 'Customer Mobile',
                keyboardType: TextInputType.phone,
                isRequired: false,
              ),
            ),
          ],
        ),
        verticalSpace5,
        Helpers.isMobile
            ? Column(
                children: [
                  AppTextField(
                    readOnly: true,
                    titleText: AppStrings.orderNo,
                    textEditingController: TextEditingController(
                      text: controller.order?.orderNumber ?? '',
                    ),
                    isRequired: false,
                  ),
                  verticalSpace10,
                  AppTextField(
                    readOnly: true,
                    titleText: AppStrings.invoiceId,
                    textEditingController: TextEditingController(
                      text:
                          "INV-${controller.order?.id?.substring(0, 5) ?? ''}",
                    ),
                    isRequired: false,
                  ),
                  verticalSpace10,
                  AppTextField(
                    readOnly: true,
                    titleText: AppStrings.tableNumber,
                    textEditingController: controller.tableNumberCtrl,
                    hintText: 'Table Number',
                    isRequired: false,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      readOnly: true,
                      titleText: AppStrings.orderNo,
                      textEditingController: TextEditingController(
                        text: controller.order?.orderNumber ?? '',
                      ),
                      isRequired: false,
                    ),
                  ),
                  horizontalSpace15,
                  Expanded(
                    child: AppTextField(
                      readOnly: true,
                      titleText: AppStrings.invoiceId,
                      textEditingController: TextEditingController(
                        text:
                            "INV-${controller.order?.id?.substring(0, 5) ?? ''}",
                      ),
                      isRequired: false,
                    ),
                  ),
                  horizontalSpace15,
                  Expanded(
                    child: AppTextField(
                      readOnly: true,
                      titleText: AppStrings.tableNumber,
                      textEditingController: controller.tableNumberCtrl,
                      hintText: 'Table Number',
                      isRequired: false,
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}
