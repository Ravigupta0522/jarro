import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';

class AdminMenuWidget extends GetView<AppMenuController> {
  const AdminMenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                topActionWidget(),
                verticalSpace10,
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: buildMenuList(),
                    ),
                  ),
                ),
                buildPagination(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMenuList() {
    return Obx(() {
      if (controller.loading()) {
        return Center(child: Helpers.getLoadingWidget());
      }
      return Wrap(
        alignment:
            Helpers.isDesktop ? WrapAlignment.start : WrapAlignment.spaceEvenly,
        runSpacing: 10,
        children: controller.menuList.map((e) => MenuItemCard(e)).toList(),
      );
    });
  }

  Widget buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage(),
        currentPage: controller.currentPage(),
        totalItem: controller.totalItem(),
        limit: controller.limit(),
        onPageChanged: (page) {
          controller.currentPage(page);
          controller.getMenuList();
        },
      );
    });
  }

  Row topActionWidget() {
    return Row(
      children: [
        searchBar(),
        horizontalSpace10,
        ActionButtonWidget(
          onPressed: () {
            // controller.getCategoryList();
            // controller.isEditMode(false);
            // controller.screenTitle(AppStrings.addMenu);
            // controller.resetController();
            // controller.selectedMenu.value = null;
            // controller.selectedCategory.value = null;
            Get.to(() => const AddMenuScreen());
          },
          buttonText: AppStrings.addMenu,
        ),
      ],
    );
  }

  Expanded searchBar() {
    return Expanded(
      child: AppTextField(
        readOnly: true,
        onTap: () {},
        hintText: AppStrings.searchMenu,
        hintStyle: f14RegularLightGrey,
        suffixIcon: Icons.search,
        suffixIconColor: Colors.grey,
      ),
    );
  }
}
