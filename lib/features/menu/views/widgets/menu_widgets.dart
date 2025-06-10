import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/menu/menu_controller.dart';
import 'package:vfoods/features/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/menu/views/widgets/menu_itemcard_widget.dart';

class MenuWidget extends GetView<AppMenuController> {
  const MenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const TopHeaderWidget(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              topActionWidget(),
              verticalSpace10,
              menuItemList(),
              // Pagination
              pagination(),
            ],
          ),
        ),
      ],
    );
  }

  Row pagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Items per page
        DropdownButton(
          value: "10 / page",
          items: ["10 / page", "20 / page", "50 / page"]
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (value) {},
        ),
        // Pagination Buttons
        Row(
          children: [
            TextButton(onPressed: () {}, child: const Text("Previous")),
            ElevatedButton(
              onPressed: () {
                controller.getMenuList();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text("1"),
            ),
            TextButton(onPressed: () {}, child: const Text("2")),
            TextButton(onPressed: () {}, child: const Text("3")),
            TextButton(onPressed: () {}, child: const Text("Next")),
          ],
        ),
      ],
    );
  }

  Obx menuItemList() {
    return Obx(() => controller.loading()
        ? Center(
            child: Helpers.getLoadingWidget(),
          )
        : Wrap(
            alignment: Helpers.isDesktop
                ? WrapAlignment.start
                : WrapAlignment.spaceEvenly,
            runSpacing: 10,
            children: controller.menuList
                .map(
                  (e) => MenuItemCard(e),
                )
                .toList(),
          ));
  }

  Row topActionWidget() {
    return Row(
      children: [
        const Expanded(
          child: AppTextField(
            hintText: AppStrings.searchMenu,
            hintStyle: f14RegularLightGrey,
            suffixIcon: Icons.search,
            suffixIconColor: Colors.grey,
          ),
        ),
        horizontalSpace10,
        ActionButtonWidget(
          onPressed: () {
            controller.getCategoryList();
            Get.to(() => const AddMenuScreen());
          },
          buttonText: AppStrings.addMenu,
        ),
      ],
    );
  }
}
