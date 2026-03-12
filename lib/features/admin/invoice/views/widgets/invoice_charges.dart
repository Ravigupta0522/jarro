import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_button.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_card_header.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_discount_section.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_payment_selection.dart';
import 'package:vfoods/features/admin/invoice/views/widgets/invoice_textfield.dart';

class CreateInvoiceCharges extends GetView<AdminInvoiceController> {
  const CreateInvoiceCharges({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Get.find<AuthController>();

    return Obx(() {
      controller.refreshTrigger.value;

      final paymentSettings = auth.paymentSettings.value;
      final charges = paymentSettings?.charges;
      final tableCharge =
          double.tryParse(controller.tableChargeCtrl.text) ?? 0.0;

      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.grey200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InvoiceCardHeader(title: AppStrings.chargesSummary.tr),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _chargeRow(AppStrings.subtotal.tr,
                      controller.subTotal.toStringAsFixed(2),
                      readOnly: true),
                  verticalSpace10,
                  if (charges != null && charges.isNotEmpty)
                    ...charges.where((charge) => charge.isActive == true).map(
                      (charge) {
                        final displayValue = charge.type == 'percentage'
                            ? '${charge.value}%'
                            : '${AppStrings.rupee.tr}${charge.value}';
                        final calculatedAmount =
                            controller.calculateChargeAmount(charge);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _chargeRow(
                            '${charge.name} ($displayValue)',
                            calculatedAmount.toStringAsFixed(2),
                            readOnly: true,
                          ),
                        );
                      },
                    ),
                  if (tableCharge > 0) ...[
                    _chargeRow(
                      AppStrings.tableCharge.tr,
                      tableCharge.toStringAsFixed(2),
                      readOnly: true,
                    ),
                    verticalSpace4,
                  ],
                  const InvoiceDiscountSection(),
                  verticalSpace15,
                  _grandTotal(controller.grandTotal),
                  verticalSpace15,
                  const InvoicePaymentSelection(),
                  verticalSpace20,
                  const SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: CreateInvoiceButton()),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _grandTotal(double? total) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(AppStrings.grandTotal.tr, style: f16BoldPrimary),
        Text(
          total?.toStringAsFixed(2) ?? '0',
          style: f16BoldPrimary,
        ),
      ],
    );
  }

  Widget _chargeRow(
    String title,
    String value, {
    bool readOnly = false,
    TextEditingController? controller,
    Function(String)? onChanged,
  }) {
    final ctrl = controller ?? TextEditingController(text: value);

    if (readOnly && controller == null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: f14BoldBlack),
          Text(value, style: f14BoldBlack),
        ],
      );
    }

    // Default styling for other editable fields
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: f14BoldBlack),
          SizedBox(
            width: 100,
            child: InvoiceField(
              controller: ctrl,
              readOnly: readOnly,
              textAlign: TextAlign.right,
              title: null,
              onChanged: onChanged,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
