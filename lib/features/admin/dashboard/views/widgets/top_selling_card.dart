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
                    Icons.star_rounded,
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
                        AppStrings.topSellingItems.tr,
                        style: f16BoldBlack.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.bestPerformers.tr,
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
                    Text(AppStrings.noSalesData.tr,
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

                  // Subtle colors for rankings
                  Color badgeColor;
                  List<Color> gradientColors;

                  if (index == 0) {
                    // Subtle gold for #1
                    badgeColor = const Color(0xFFD97706);
                    gradientColors = [
                      const Color(0xFFF59E0B),
                      const Color(0xFFD97706),
                    ];
                  } else if (index == 1) {
                    // Subtle silver for #2
                    badgeColor = const Color(0xFF64748B);
                    gradientColors = [
                      const Color(0xFF94A3B8),
                      const Color(0xFF64748B),
                    ];
                  } else if (index == 2) {
                    // Subtle bronze for #3
                    badgeColor = const Color(0xFFEA580C);
                    gradientColors = [
                      const Color(0xFFF97316),
                      const Color(0xFFEA580C),
                    ];
                  } else {
                    // App primary color for others
                    badgeColor = AppColors.primary;
                    gradientColors = [
                      AppColors.primary,
                      AppColors.primary.withOpacity(0.8),
                    ];
                  }

                  return Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: gradientColors,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: badgeColor.withOpacity(0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "#${index + 1}",
                            style: f14BoldBlack.copyWith(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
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
                              item.itemName ?? AppStrings.unknown.tr,
                              style: f14BoldBlack.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${item.totalQuantity} ${AppStrings.sold.tr}",
                              style: f12RegularGrey.copyWith(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${AppStrings.rupeeSymbol.tr}${(item.totalRevenue ?? 0).toStringAsFixed(0)}",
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
