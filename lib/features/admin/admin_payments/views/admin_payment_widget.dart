import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/filter_chip.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/payment_list.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/status_chip_pagination.dart';

class AdminPaymentWidgets extends GetView<AdminPaymentsController> {
  const AdminPaymentWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            if (Helpers.isDesktop)
              const AdminHeaderWidget(showBackButton: false),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Message Banner - At Top
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.blue.shade700, size: 20),
                        horizontalSpace10,
                        Expanded(
                          child: Text(
                            AppStrings.paymentInfoMessage,
                            style: f14RegularBlack.copyWith(
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  verticalSpace15,

                  buildFilterChips(controller),
                  verticalSpace20,

                  /// 🔹 LIST AREA
                  Expanded(
                    child: Obx(() {
                      if (controller.loading()) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (controller.paymentsList.isEmpty) {
                        return EmptyStateWidget(
                          imagePath: Assets.icons.emptyState.path,
                          title: AppStrings.noPaymentsFound,
                        );
                      }

                      return buildPaymentsList(controller);
                    }),
                  ),

                  /// 🔹 FIXED PAGINATION (BOTTOM)
                  verticalSpace10,
                  buildPagination(controller),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
