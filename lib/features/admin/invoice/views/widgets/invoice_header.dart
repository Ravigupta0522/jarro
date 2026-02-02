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
                hintText: AppStrings.customerNameHint,
                isRequired: false,
              ),
            ),
            horizontalSpace15,
            Expanded(
              child: AppTextField(
                readOnly: true,
                titleText: AppStrings.mobile,
                textEditingController: controller.userMobileCtrl,
                hintText: AppStrings.customerMobileHint,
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
                          "${AppStrings.invoicePrefix}${controller.order?.id?.substring(0, 5) ?? ''}",
                    ),
                    isRequired: false,
                  ),
                  verticalSpace10,
                  AppTextField(
                    readOnly: true,
                    titleText: AppStrings.tableNumber,
                    textEditingController: controller.tableNumberCtrl,
                    hintText: AppStrings.tableNumber,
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
                            "${AppStrings.invoicePrefix}${controller.order?.id?.substring(0, 5) ?? ''}",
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
                      hintText: AppStrings.tableNumber,
                      isRequired: false,
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}
