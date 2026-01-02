import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';

import '../../../../../core/helpers/exports.dart';

Widget buildStatusChip(String? status) {
  Color bgColor;
  Color textColor;
  String displayText;

  switch (status) {
    case 'pending_verification':
      bgColor = AppColors.orange.withOpacity(0.1);
      textColor = AppColors.orange;
      displayText = AppStrings.pendingVerification;
      break;
    case 'verified':
      bgColor = AppColors.green.withOpacity(0.1);
      textColor = AppColors.green;
      displayText = AppStrings.verified;
      break;
    case 'rejected':
      bgColor = AppColors.red.withOpacity(0.1);
      textColor = AppColors.red;
      displayText = AppStrings.rejected;
      break;
    default:
      bgColor = AppColors.grey200;
      textColor = AppColors.grey600;
      displayText = 'Unknown';
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      displayText,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    ),
  );
}

Widget buildPagination(AdminPaymentsController controller) {
  return Obx(() {
    return CommonPaginationWidget(
      totalPage: controller.totalPage.value,
      currentPage: controller.currentPage.value,
      totalItem: controller.totalItem.value,
      limit: controller.limit.value,
      onPageChanged: (page) => controller.onPageChanged(page),
    );
  });
}
