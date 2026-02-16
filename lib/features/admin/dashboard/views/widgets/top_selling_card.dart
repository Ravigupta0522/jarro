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
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.topSellingItems,
              style: f16BoldBlack.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            verticalSpace4,
            Text(
              AppStrings.bestPerformers,
              style: f12RegularGrey.copyWith(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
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
                separatorBuilder: (c, i) => Divider(
                  height: 24,
                  color: Colors.grey.shade200,
                ),
                itemBuilder: (context, index) {
                  final item = topItems[index];
                  return Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary.withOpacity(0.9),
                              AppColors.primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "#${index + 1}",
                            style: f14BoldBlack.copyWith(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      horizontalSpace12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.itemName ?? AppStrings.unknown,
                              style: f14BoldBlack.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${item.totalQuantity} ${AppStrings.sold}",
                              style: f12RegularGrey.copyWith(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${AppStrings.rupeeSymbol}${(item.totalRevenue ?? 0).toStringAsFixed(0)}",
                        style: f14BoldBlack.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                        ),
                      ),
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
