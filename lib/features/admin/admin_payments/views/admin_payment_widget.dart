import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/filter_chip.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/payment_list.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/status_chip_pagination.dart';

class AdminPaymentWidgets extends GetView<AdminPaymentsController> {
  const AdminPaymentWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    if (Helpers.isMobile) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: _mobileLayout(),
      );
    }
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

  Widget _mobileLayout() {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: f14SemiboldBlack,
              onTap: (index) {
                switch (index) {
                  case 0:
                    controller.filterByStatus(PaymentStatus.pending);
                    break;
                  case 1:
                    controller.filterByStatus(PaymentStatus.verified);
                    break;
                  case 2:
                    controller.filterByStatus(PaymentStatus.rejected);
                    break;
                }
              },
              tabs: const [
                Tab(text: AppStrings.pending),
                Tab(text: AppStrings.verified),
                Tab(text: AppStrings.rejected),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMobileList(), // Shared List View
                _buildMobileList(),
                _buildMobileList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList() {
    return Obx(() {
      if (controller.loading()) {
        return const Center(
            child: CircularProgressIndicator(color: AppColors.primary));
      }

      if (controller.paymentsList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(Assets.icons.emptyState.path, height: 150),
              verticalSpace10,
              const Text(AppStrings.noPaymentsFound, style: f14RegularGrey),
            ],
          ),
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: controller.paymentsList.length,
              separatorBuilder: (context, index) => verticalSpace12,
              itemBuilder: (context, index) {
                final payment = controller.paymentsList[index];
                return _mobilePaymentCard(payment);
              },
            ),
          ),
          buildPagination(controller),
        ],
      );
    });
  }

  Widget _mobilePaymentCard(payment) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(payment.user?.name ?? AppStrings.notAvailable,
                      style: f14BoldBlack),
                  Text(payment.user?.mobile ?? AppStrings.notAvailable,
                      style: f12RegularGrey),
                ],
              ),
              buildStatusChip(payment.status),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(AppStrings.amount, style: f10RegularGrey),
                  Text('₹${payment.amount ?? 0}', style: f14BoldPrimary),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(AppStrings.submittedOn, style: f10RegularGrey),
                  Text(
                    payment.submittedAt != null
                        ? Helpers.format(payment.submittedAt,
                            pattern: 'dd MMM, hh:mm a')
                        : AppStrings.notAvailable,
                    style: f12SemiboldBlack,
                  ),
                ],
              ),
            ],
          ),
          if (payment.status == AppStrings.statusPendingVerification ||
              payment.screenshotUrl != null) ...[
            verticalSpace12,
            Row(
              children: [
                if (payment.screenshotUrl != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          showProcessPaymentDialog(controller, payment),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(AppStrings.viewScreenshot,
                          style: f12BoldPrimary),
                    ),
                  ),
                if (payment.status == AppStrings.statusPendingVerification) ...[
                  horizontalSpace10,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (payment.id != null) {
                          controller.approvePayment(payment);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child:
                          const Text(AppStrings.approve, style: f12BoldWhite),
                    ),
                  ),
                  horizontalSpace10,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (payment.id != null) {
                          showRejectDialog(controller, payment.id!);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(AppStrings.reject, style: f12BoldWhite),
                    ),
                  ),
                ],
              ],
            ),
          ]
        ],
      ),
    );
  }
}
