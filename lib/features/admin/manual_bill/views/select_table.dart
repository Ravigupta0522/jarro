import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/select_menu.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/manual_table_card.dart';
import 'package:vfoods/features/admin/orders/views/widgets/blur_overlay_dailog.dart';

class ManualBillingTableScreen extends GetView<ManualBillController> {
  const ManualBillingTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final isSubscribed = authController.hasActiveSubscription;

      return Scaffold(
        backgroundColor: AppColors.white,
        body: LayoutBuilder(builder: (context, constraints) {
          return Stack(
            children: [
              Column(
                children: [
                  if (Helpers.isDesktop)
                    const AdminHeaderWidget(showBackButton: false),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _statusItem(AppStrings.available.tr),
                        horizontalSpace16,
                        _statusItem(AppStrings.occupied.tr),
                        horizontalSpace16,
                        _statusItem(AppStrings.reserved.tr),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      if (controller.loading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (controller.tableList.isEmpty) {
                        return Center(
                            child: Text(AppStrings.noTablesFound.tr));
                      }

                      final cardWidth =
                          Helpers.isMobile ? (Helpers.width - 48) / 2 : 180.0;

                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.start,
                            spacing: 16,
                            runSpacing: 16,
                            children: controller.tableList.map((table) {
                              return ManualTableCard(
                                table: table,
                                width: cardWidth,
                                onTap: () {
                                  controller.setSelectedTable(table);

                                  Get.to(() => const ManualBillingMenuScreen());
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              if (!isSubscribed) blurOverlay(),
            ],
          );
        }),
      );
    });
  }

  Widget _statusItem(String status) {
    final color = OrderStatusX.tableStatusColor(status);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        horizontalSpace8,
        Text(
          status.capitalizeFirstLetter(),
          style: f12RegularGrey,
        ),
      ],
    );
  }
}
