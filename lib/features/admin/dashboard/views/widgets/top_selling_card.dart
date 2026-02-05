import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';

class TopSellingCard extends StatelessWidget {
  const TopSellingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = Get.isRegistered<AnalyticsController>()
          ? Get.find<AnalyticsController>()
          : Get.put(AnalyticsController());
      final dashboardData = controller.dashboardResponse.value?.data;
      final topItems = dashboardData?.topItems ?? [];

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
            const Text(AppStrings.topSellingItems, style: f16BoldBlack),
            verticalSpace4,
            const Text(AppStrings.bestPerformers, style: f12RegularGrey),
            verticalSpace20,
            if (topItems.isEmpty)
              SizedBox(
                height: 200,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.eco_outlined,
                        size: 48, color: Colors.grey.withOpacity(0.3)),
                    verticalSpace12,
                    Text(AppStrings.noSalesData,
                        style: f14RegularGrey.copyWith(
                            color: AppColors.textSecondary)),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topItems.length > 5 ? 5 : topItems.length,
                separatorBuilder: (c, i) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final item = topItems[index];
                  return Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                            child: Text("#${index + 1}",
                                style: f14BoldBlack.copyWith(
                                    color: AppColors.primary))),
                      ),
                      horizontalSpace12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.itemName ?? AppStrings.unknown,
                              style: f14BoldBlack,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text("${item.totalQuantity} ${AppStrings.sold}",
                                style: f12RegularGrey),
                          ],
                        ),
                      ),
                      Text(
                          "${AppStrings.rupeeSymbol}${(item.totalRevenue ?? 0).toStringAsFixed(0)}",
                          style: f14BoldBlack),
                    ],
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}
