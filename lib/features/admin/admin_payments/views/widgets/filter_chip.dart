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
            label: AppStrings.pendingVerification.tr,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.pending,
            onTap: () => controller.filterByStatus(PaymentStatus.pending),
          ),
          buildFilterChip(
            label: AppStrings.verified.tr,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.verified,
            onTap: () => controller.filterByStatus(PaymentStatus.verified),
          ),
          buildFilterChip(
            label: AppStrings.rejected.tr,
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
  return HoverWidget(
    onTap: onTap,
    builder: (isHovered) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        transform: isHovered
            ? (Matrix4.identity()..translate(0.0, -2.0, 0.0))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.grey300,
          ),
          boxShadow: isHovered
              ? [
                  BoxShadow(
                    color: (isSelected ? AppColors.primary : AppColors.grey)
                        .withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: isSelected ? f14SemiBoldWhite : f14SemiboldGrey,
        ),
      );
    },
  );
}
