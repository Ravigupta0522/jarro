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
                filterRow(),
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

  Widget filterRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          return Row(
            children: [
              GestureDetector(
                onTap: () {
                  controller.filterCategory.value = null;
                  controller.applyFilters();
                },
                child: filterChip(
                  AppStrings.all,
                  controller.filterCategory.value == null,
                  count: controller.filterCategory.value == null
                      ? controller.menuList.length
                      : null,
                ),
              ),
              horizontalSpace10,
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: controller.categories.map((cat) {
                      final isSelected =
                          controller.filterCategory.value?.id == cat.id;

                      final count = controller.menuList
                          .where((m) => m.categoryId == cat.id)
                          .length;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: GestureDetector(
                          onTap: () {
                            if (isSelected) {
                              controller.filterCategory.value = null;
                            } else {
                              controller.filterCategory.value = cat;
                            }
                            controller.applyFilters();
                          },
                          child: filterChip(cat.name ?? '', isSelected,
                              count: isSelected ? count : null),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          );
        }),

        verticalSpace10,

        // Availability Chips
        Obx(() {
          final options = [
            AppStrings.all,
            AppStrings.available,
            AppStrings.unavailable
          ];
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map((option) {
                final isSelected =
                    controller.filterAvailability.value == option;
                final count = option == AppStrings.all
                    ? controller.menuList.length
                    : option == AppStrings.available
                        ? controller.menuList
                            .where((m) => m.isAvailable == true)
                            .length
                        : controller.menuList
                            .where((m) => m.isAvailable == false)
                            .length;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      if (isSelected) {
                        controller.filterAvailability.value = AppStrings.all;
                      } else {
                        controller.filterAvailability.value = option;
                      }
                      controller.applyFilters();
                    },
                    child: filterChip(option, isSelected,
                        count: isSelected ? count : count),
                  ),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }

  Widget filterChip(String label, bool isSelected, {int? count}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.grey200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.white : AppColors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (isSelected && count != null)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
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

      final screenWidth = Get.width;
      const horizontalPadding = 36.0;
      const spacing = 8.0;
      int cardCount = (screenWidth / 280).floor();
      cardCount = cardCount > 0 ? cardCount : 1;

      final cardWidth =
          ((screenWidth - horizontalPadding - (spacing * (cardCount - 1))) /
                  cardCount)
              .toDouble();

      final menuToShow = (controller.filterCategory.value == null &&
              controller.filterAvailability.value == AppStrings.all)
          ? controller.menuList
          : controller.filteredMenuList;

      if (menuToShow.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              AppStrings.noMenuItemFound,
              style: f16BoldGrey,
            ),
          ),
        );
      }

      return Wrap(
        alignment: WrapAlignment.start,
        spacing: spacing,
        runSpacing: 5,
        children: menuToShow.map((menuItem) {
          return SizedBox(
            width: cardWidth,
            child: MenuItemCard(menuItem),
          );
        }).toList(),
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
        suffixIconColor: AppColors.grey,
      ),
    );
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
}
