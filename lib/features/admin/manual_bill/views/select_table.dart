import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/select_menu.dart';

class ManualBillingTableScreen extends GetView<ManualBillController> {
  const ManualBillingTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(showBackButton: false),
          Expanded(
            child: Obx(() {
              if (controller.loading.value) {
                return Center(child: Helpers.getLoadingWidget());
              }

              if (controller.tableList.isEmpty) {
                return const Center(child: Text("No table found"));
              }

              final crossAxisCount =
                  Helpers.isMobile ? 2 : Helpers.width ~/ 220;

              return Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  itemCount: controller.tableList.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemBuilder: (ctx, i) {
                    final table = controller.tableList[i];
                    return GestureDetector(
                      onTap: () {
                        controller.setSelectedTable(table);

                        // Table के QR code से menu fetch कराओ
                        controller.getMenuList(categoryId: null);

                        // Navigate to menu selection screen
                        Get.to(() => const ManualBillingMenuScreen());
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getBorderColor(table.status),
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              spreadRadius: 1,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Cap: ${table.capacity.toString()}",
                              style: f14RegularGrey,
                            ),
                            const Icon(Icons.table_restaurant,
                                size: 45, color: AppColors.primary),
                            verticalSpace5,
                            Text(
                              table.tableNumber ?? "Table",
                              style: f20BoldBlack,
                            ),
                            RichText(
                              text: TextSpan(
                                children: [
                                  const TextSpan(
                                    text: "Loc: ",
                                    style: f14BoldGrey,
                                  ),
                                  TextSpan(
                                    text: table.location.toString(),
                                    style: f14RegularGrey,
                                  ),
                                ],
                              ),
                            ),
                            verticalSpace5,
                            Text(
                              " ${table.status?.capitalizeFirstLetter()}",
                              style: f14RegularGrey.copyWith(
                                color: _getBorderColor(table.status),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

Color _getBorderColor(String? status) {
  switch (status?.toLowerCase()) {
    case "available":
      return Colors.green;
    case "occupied":
      return Colors.red;
    case "reserved":
      return Colors.orange;
    default:
      return AppColors.grey.withOpacity(.3);
  }
}
