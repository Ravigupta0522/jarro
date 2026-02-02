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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.salesSummary, style: f16BoldBlack),
            verticalSpace4,
            const Text(AppStrings.overviewOfPerformance, style: f12RegularGrey),
            verticalSpace20,
            Row(
              children: [
                Expanded(
                  child: _buildSummaryMetric(AppStrings.totalRevenue,
                      "${AppStrings.rupeeSymbol}${totalRevenue.toStringAsFixed(2)}"),
                ),
                horizontalSpace12,
                Expanded(
                  child: _buildSummaryMetric(
                      AppStrings.totalOrders, "$totalOrders"),
                ),
                horizontalSpace12,
                Expanded(
                  child: _buildSummaryMetric(AppStrings.avgOrderValue,
                      "${AppStrings.rupeeSymbol}${avgOrderValue.toStringAsFixed(2)}"),
                ),
              ],
            ),
            verticalSpace20,
            const Divider(height: 1),
            verticalSpace20,
            const Text(AppStrings.revenueBreakdown, style: f14BoldBlack),
            verticalSpace12,
            _buildBreakdownRow(AppStrings.subTotal, breakdown?.subTotal ?? 0),
            verticalSpace8,
            _buildBreakdownRow(
                AppStrings.appliedCharges, breakdown?.appliedCharges ?? 0),
            verticalSpace8,
            _buildBreakdownRow(AppStrings.discount, breakdown?.discount ?? 0,
                isDestructive: true),
          ],
        ),
      );
    });
  }

  Widget _buildSummaryMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: f12RegularGrey,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: f16BoldBlack,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(String label, num amount,
      {bool isDestructive = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: f14RegularGrey.copyWith(color: AppColors.textSecondary)),
        Text(
          "${AppStrings.rupeeSymbol}${amount.toStringAsFixed(2)}",
          style: f14BoldBlack.copyWith(
            color: isDestructive ? Colors.red : Colors.black,
          ),
        ),
      ],
    );
  }
}
