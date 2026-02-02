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
      backgroundColor: AppColors.white,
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
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(AppStrings.ordersManagement),
                    Helpers.isDesktop ? verticalSpace8 : verticalSpace5,
                    OrdersMetricsSection(
                        maxWidth: constraints.maxWidth, isDesktop: isDesktop),
                    Helpers.isDesktop ? verticalSpace20 : verticalSpace15,
                    _buildSectionTitle(AppStrings.inventoryManagement),
                    Helpers.isDesktop ? verticalSpace8 : verticalSpace5,
                    InventoryMetricsSection(
                        maxWidth: constraints.maxWidth, isDesktop: isDesktop),
                    Helpers.isDesktop ? verticalSpace20 : verticalSpace15,
                    _buildSectionTitle(AppStrings.salesSummary),
                    Helpers.isDesktop ? verticalSpace8 : verticalSpace5,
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
    return Text(
      title,
      style: f16BoldBlack,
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
