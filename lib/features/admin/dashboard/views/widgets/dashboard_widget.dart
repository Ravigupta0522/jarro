import 'package:vfoods/core/helpers/exports.dart';
import 'orders_metrics_section.dart';
import 'inventory_metrics_section.dart';
import 'sales_trend_card.dart';
import 'top_selling_card.dart';

class DashboardWidget extends GetView<DashboardController> {
  final bool isDesktop;
  const DashboardWidget({super.key, this.isDesktop = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Subtle light grey background
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isDesktop
                ? const AdminHeaderWidget(showBackButton: false)
                : const SizedBox.shrink(),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(AppStrings.ordersManagement),
                    Helpers.isDesktop ? verticalSpace12 : verticalSpace8,
                    OrdersMetricsSection(
                        maxWidth: constraints.maxWidth, isDesktop: isDesktop),
                    Helpers.isDesktop ? verticalSpace24 : verticalSpace20,
                    _buildSectionTitle(AppStrings.inventoryManagement),
                    Helpers.isDesktop ? verticalSpace12 : verticalSpace8,
                    InventoryMetricsSection(
                        maxWidth: constraints.maxWidth, isDesktop: isDesktop),
                    Helpers.isDesktop ? verticalSpace24 : verticalSpace20,
                    _buildSectionTitle(AppStrings.salesSummary),
                    Helpers.isDesktop ? verticalSpace12 : verticalSpace8,
                    _buildSalesAndTopItemsSection(
                        constraints.maxWidth, context),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: f16BoldBlack.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildSalesAndTopItemsSection(double maxWidth, BuildContext context) {
    if (isDesktop && maxWidth > 620) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(flex: 3, child: TopSellingCard()),
          horizontalSpace16,
          const Expanded(flex: 3, child: SalesTrendCard()),
        ],
      );
    } else {
      return Column(
        children: [
          const TopSellingCard(),
          verticalSpace12,
          const SalesTrendCard(),
        ],
      );
    }
  }
}
