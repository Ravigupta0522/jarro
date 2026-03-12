import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';

class SalesTrendCard extends StatelessWidget {
  const SalesTrendCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = Get.isRegistered<AnalyticsController>()
          ? Get.find<AnalyticsController>()
          : Get.put(AnalyticsController());

      final dashboardData = controller.dashboardResponse.value?.data;
      final summary = dashboardData?.summary;
      final breakdown = summary?.revenueBreakdown;

      double totalRevenue = (summary?.totalRevenue ?? 0).toDouble();
      int totalOrders = (summary?.totalOrders ?? 0).toInt();
      double avgOrderValue = (summary?.avgOrderValue ?? 0).toDouble();

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppColors.background,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.border,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.trending_up_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.salesSummary.tr,
                        style: f16BoldBlack.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.overviewOfPerformance.tr,
                        style: f12RegularGrey.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            verticalSpace20,
            Row(
              children: [
                Expanded(
                  child: _buildSummaryMetric(AppStrings.totalRevenue.tr,
                      "${AppStrings.rupeeSymbol.tr}${totalRevenue.toStringAsFixed(2)}"),
                ),
                horizontalSpace12,
                Expanded(
                  child: _buildSummaryMetric(
                      AppStrings.totalOrders.tr, "$totalOrders"),
                ),
                horizontalSpace12,
                Expanded(
                  child: _buildSummaryMetric(AppStrings.avgOrderValue.tr,
                      "${AppStrings.rupeeSymbol.tr}${avgOrderValue.toStringAsFixed(2)}"),
                ),
              ],
            ),
            verticalSpace15,
            Divider(height: 1, color: Colors.grey.shade200),
            verticalSpace15,
            Text(
              AppStrings.revenueBreakdown.tr,
              style: f14BoldBlack.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            verticalSpace12,
            _buildBreakdownRow(
                AppStrings.subTotal.tr, breakdown?.subTotal ?? 0),
            verticalSpace8,
            _buildBreakdownRow(
                AppStrings.appliedCharges.tr, breakdown?.appliedCharges ?? 0),
            verticalSpace8,
            _buildBreakdownRow(AppStrings.discount.tr, breakdown?.discount ?? 0,
                isDestructive: true),
          ],
        ),
      );
    });
  }

  Widget _buildSummaryMetric(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.background,
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: f12RegularGrey.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: f16BoldBlack.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.black,
              letterSpacing: -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, num amount,
      {bool isDestructive = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: f14RegularGrey.copyWith(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          "${AppStrings.rupeeSymbol.tr}${amount.toStringAsFixed(2)}",
          style: f14BoldBlack.copyWith(
            color: isDestructive ? Colors.red.shade600 : AppColors.black,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
