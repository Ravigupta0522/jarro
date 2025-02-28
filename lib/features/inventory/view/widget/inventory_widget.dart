import 'package:vfoods/core/helpers/exports.dart';

import 'package:vfoods/features/inventory/inventory_controller.dart';

class InventoryWidget extends GetView<InventoryController> {
  const InventoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: SizedBox(
      height: Get.height,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (Helpers.isDesktop) const TopHeaderWidget(),
            menuButtons(),
          ],
        ),
      ),
    ));
  }

  Wrap menuButtons() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        DashboardButton(
          iconPath: Assets.svg.categories.path,
          itemCount: "12",
          itemName: AppStrings.categories,
          onTap: () {},
        ),
        DashboardButton(
          iconPath: Assets.svg.foodProducts.path,
          itemCount: "10",
          itemName: AppStrings.inventory,
          onTap: () {},
        ),
        DashboardButton(
          iconPath: Assets.svg.tables.path,
          itemCount: "10",
          itemName: AppStrings.tables,
          onTap: () {},
        ),
      ],
    );
  }
}
