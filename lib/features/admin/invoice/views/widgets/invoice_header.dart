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
                titleText: AppStrings.name.tr,
                textEditingController: controller.userNameCtrl,
                hintText: AppStrings.customerNameHint.tr,
                isRequired: false,
              ),
            ),
            horizontalSpace15,
            Expanded(
              child: AppTextField(
                readOnly: true,
                titleText: AppStrings.mobile.tr,
                textEditingController: controller.userMobileCtrl,
                hintText: AppStrings.customerMobileHint.tr,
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
                    titleText: AppStrings.orderNo.tr,
                    textEditingController: TextEditingController(
                      text: controller.order?.orderNumber ?? '',
                    ),
                    isRequired: false,
                  ),
                  verticalSpace10,
                  AppTextField(
                    readOnly: true,
                    titleText: AppStrings.invoiceId.tr,
                    textEditingController: TextEditingController(
                      text:
                          "${AppStrings.invoicePrefix.tr}${controller.order?.id?.substring(0, 5) ?? ''}",
                    ),
                    isRequired: false,
                  ),
                  verticalSpace10,
                  AppTextField(
                    readOnly: true,
                    titleText: AppStrings.tableNumber.tr,
                    textEditingController: controller.tableNumberCtrl,
                    hintText: AppStrings.tableNumber.tr,
                    isRequired: false,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      readOnly: true,
                      titleText: AppStrings.orderNo.tr,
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
                      titleText: AppStrings.invoiceId.tr,
                      textEditingController: TextEditingController(
                        text:
                            "${AppStrings.invoicePrefix.tr}${controller.order?.id?.substring(0, 5) ?? ''}",
                      ),
                      isRequired: false,
                    ),
                  ),
                  horizontalSpace15,
                  Expanded(
                    child: AppTextField(
                      readOnly: true,
                      titleText: AppStrings.tableNumber.tr,
                      textEditingController: controller.tableNumberCtrl,
                      hintText: AppStrings.tableNumber.tr,
                      isRequired: false,
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}
