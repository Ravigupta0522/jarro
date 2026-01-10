import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';

import '../../../../../core/helpers/exports.dart';

Widget buildFilterChips(AdminPaymentsController controller) {
  return Obx(() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          buildFilterChip(
            label: AppStrings.pendingVerification,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.pending,
            onTap: () => controller.filterByStatus(PaymentStatus.pending),
          ),
          buildFilterChip(
            label: AppStrings.verified,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.verified,
            onTap: () => controller.filterByStatus(PaymentStatus.verified),
          ),
          buildFilterChip(
            label: AppStrings.rejected,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.rejected,
            onTap: () => controller.filterByStatus(PaymentStatus.rejected),
          ),
        ],
      ),
    );
  });
}

Widget buildFilterChip({
  required String label,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.grey300,
        ),
      ),
      child: Text(
        label,
        style: isSelected ? f14SemiBoldWhite : f14SemiboldGrey,
      ),
    ),
  );
}
