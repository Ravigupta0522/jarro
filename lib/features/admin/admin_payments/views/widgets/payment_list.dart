import 'package:intl/intl.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/payment_dailog.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/status_chip_pagination.dart';

import '../../../../../core/helpers/exports.dart';
import '../../../../../core/models/response_model/payments/get_payment_res.dart';

Widget buildPaymentsList(AdminPaymentsController controller) {
  return LayoutBuilder(
    builder: (context, constraints) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: AppColors.primary.withOpacity(0.15)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                    AppColors.primary.withOpacity(0.08)),
                headingTextStyle:
                    f16BoldBlack.copyWith(color: AppColors.primary),
                dataRowColor:
                    MaterialStateProperty.resolveWith<Color?>((states) {
                  if (states.contains(MaterialState.hovered)) {
                    return AppColors.primary.withOpacity(0.04);
                  }
                  return null;
                }),
                dividerThickness: 0.7,
                columnSpacing: constraints.maxWidth > 600 ? 24 : 12,
                horizontalMargin: 16,
                columns: _buildColumns(controller),
                rows: controller.paymentsList
                    .map((payment) => _buildRow(controller, payment))
                    .toList(),
                dataTextStyle: f14RegularGrey,
              ),
            ),
          ),
        ),
      );
    },
  );
}

List<DataColumn> _buildColumns(AdminPaymentsController controller) {
  return const [
    DataColumn(label: Text(AppStrings.customer)),
    DataColumn(label: Text(AppStrings.table)),
    DataColumn(label: Text(AppStrings.totalAmount)),
    DataColumn(label: Text(AppStrings.submittedOn)),
    DataColumn(label: Text(AppStrings.status)),
    DataColumn(label: Text(AppStrings.screenshot)),
    DataColumn(label: Text(AppStrings.actions)),
  ];
}

DataRow _buildRow(
    AdminPaymentsController controller, PaymentSubmission payment) {
  return DataRow(
    cells: [
      DataCell(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(payment.user?.name ?? 'N/A', style: f14SemiboldBlack),
            Text(payment.user?.mobile ?? 'N/A', style: f12RegularGrey),
          ],
        ),
      ),
      DataCell(Text(payment.tableId?.tableNumber ?? 'N/A')),
      DataCell(Text('${AppStrings.rupee}${payment.amount ?? 0}')),
      DataCell(
        Text(
          payment.submittedAt != null
              ? DateFormat('dd MMM yyyy, hh:mm a').format(payment.submittedAt!)
              : 'N/A',
        ),
      ),
      DataCell(buildStatusChip(payment.status)),
      DataCell(
        payment.screenshotUrl != null
            ? InkWell(
                onTap: () => _showProcessPaymentDialog(controller, payment),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(AppStrings.viewScreenshot,
                      style: f12BoldPrimary),
                ),
              )
            : const Text('N/A'),
      ),
      DataCell(
        payment.status == 'pending_verification'
            ? Row(
                children: [
                  _buildActionButton(
                      label: AppStrings.accept,
                      color: AppColors.green,
                      icon: Icons.check_circle_outline,
                      onTap: () {
                        if (payment.id != null) {
                          controller.approvePayment(payment.id!);
                        }
                      }),
                  horizontalSpace10,
                  _buildActionButton(
                    label: AppStrings.reject,
                    color: AppColors.red,
                    icon: Icons.cancel_outlined,
                    onTap: () {
                      if (payment.id != null) {
                        showRejectDialog(controller, payment.id!);
                      }
                    },
                  ),
                ],
              )
            : Text(
                payment.status == 'verified'
                    ? AppStrings.verified
                    : AppStrings.rejected,
                style: TextStyle(
                  color: payment.status == 'verified'
                      ? AppColors.green
                      : AppColors.red,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
      ),
    ],
  );
}

Widget _buildActionButton({
  required String label,
  required Color color,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return OutlinedButton.icon(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color.withOpacity(0.5)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    icon: Icon(icon, size: 16),
    label: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

void _showProcessPaymentDialog(
    AdminPaymentsController controller, PaymentSubmission payment) {
  Get.dialog(
    ProcessPaymentDialog(
      payment: payment,
      controller: controller,
    ),
    barrierDismissible: false,
  );
}

void showRejectDialog(AdminPaymentsController controller, String paymentId) {
  final TextEditingController reasonController = TextEditingController();
  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Reject Payment", style: f18BoldBlack),
            verticalSpace10,
            const Text("Enter reason for rejection:", style: f14RegularGrey),
            verticalSpace10,
            AppTextField(
              textEditingController: reasonController,
              hintText: "Reason...",
              maxLines: 3,
              isRequired: false,
            ),
            verticalSpace20,
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text("Cancel"),
                ),
                horizontalSpace10,
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (reasonController.text.trim().isNotEmpty) {
                      Get.back();
                      controller.rejectPayment(
                          paymentId, reasonController.text.trim());
                    } else {
                      Get.snackbar("Error", "Please enter a reason",
                          backgroundColor: AppColors.red,
                          colorText: Colors.white);
                    }
                  },
                  child: const Text("Reject",
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            )
          ],
        ),
      ),
    ),
  );
}
