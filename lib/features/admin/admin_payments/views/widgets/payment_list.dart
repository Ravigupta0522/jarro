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
                dataRowMinHeight: 65,
                dataRowMaxHeight: 80,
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
        Container(
          constraints: const BoxConstraints(minWidth: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(payment.user?.name ?? 'N/A', style: f14SemiboldBlack),
              Text(payment.user?.mobile ?? 'N/A', style: f12RegularGrey),
            ],
          ),
        ),
      ),
      DataCell(
        Container(
          constraints: const BoxConstraints(minWidth: 60),
          child: Text(payment.tableId?.tableNumber ?? 'N/A'),
        ),
      ),
      DataCell(
        Container(
          constraints: const BoxConstraints(minWidth: 100),
          child: Text('${AppStrings.rupee}${payment.amount ?? 0}'),
        ),
      ),
      DataCell(
        Container(
          constraints: const BoxConstraints(minWidth: 150),
          child: Text(
            payment.submittedAt != null
                ? Helpers.format(payment.submittedAt,
                    pattern: 'dd MMM yyyy, hh:mm a')
                : 'N/A',
            overflow: TextOverflow.visible,
            softWrap: true,
          ),
        ),
      ),
      DataCell(
        Container(
          constraints: const BoxConstraints(minWidth: 100),
          child: buildStatusChip(payment.status),
        ),
      ),
      DataCell(
        Container(
          constraints: const BoxConstraints(minWidth: 120),
          child: payment.screenshotUrl != null
              ? HoverWidget(
                  onTap: () => _showProcessPaymentDialog(controller, payment),
                  builder: (isHovered) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      transform: isHovered
                          ? (Matrix4.identity()..scale(1.05))
                          : Matrix4.identity(),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: isHovered
                            ? Border.all(color: AppColors.primary, width: 1)
                            : Border.all(color: Colors.transparent, width: 1),
                      ),
                      child: const Text(AppStrings.viewScreenshot,
                          style: f12BoldPrimary),
                    );
                  },
                )
              : const Text('N/A'),
        ),
      ),
      DataCell(
        Container(
          constraints: const BoxConstraints(minWidth: 180),
          child: payment.status == 'pending_verification'
              ? Row(
                  children: [
                    _buildActionButton(
                        label: AppStrings.accept,
                        color: AppColors.green,
                        icon: Icons.check_circle_outline,
                        onTap: () {
                          if (payment.id != null) {
                            controller.approvePayment(payment);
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
  return HoverWidget(
    onTap: onTap,
    builder: (isHovered) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: isHovered
            ? (Matrix4.identity()..translate(0.0, -2.0, 0.0))
            : Matrix4.identity(),
        child: OutlinedButton.icon(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(
                color: isHovered ? color : color.withOpacity(0.5),
                width: isHovered ? 1.5 : 1.0),
            backgroundColor: isHovered ? color.withOpacity(0.05) : null,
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
        ),
      );
    },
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
