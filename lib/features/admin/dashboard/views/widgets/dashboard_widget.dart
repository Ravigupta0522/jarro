import 'package:vfoods/core/helpers/exports.dart';
import 'dashboard_inventory_section.dart';
import 'dashboard_orders_section.dart';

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
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardOrdersSection(isDesktop: isDesktop),
                    isDesktop ? verticalSpace15 : verticalSpace20,
                    _buildSectionTitle(AppStrings.inventorySnapshot),
                    isDesktop ? verticalSpace10 : verticalSpace10,
                    DashboardInventorySection(isDesktop: isDesktop),
                    isDesktop ? verticalSpace15 : verticalSpace20,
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
      style: f18BoldBlack,
    );
  }
}
