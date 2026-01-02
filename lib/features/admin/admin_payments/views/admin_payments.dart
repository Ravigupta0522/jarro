import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/filter_chip.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/payment_list.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/status_chip_pagination.dart';

class AdminPaymentsScreen extends GetView<AdminPaymentsController> {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(showBackButton: false),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.payment_outlined,
                                size: 80,
                                color: AppColors.grey400,
                              ),
                              verticalSpace20,
                              const Text(
                                AppStrings.noPaymentsFound,
                                style: f16SemiBoldGrey,
                              ),
                            ],
                          ),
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
          ),
        ],
      ),
    );
  }
}
