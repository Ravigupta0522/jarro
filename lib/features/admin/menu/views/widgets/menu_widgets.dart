import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';

class MenuWidget extends GetView<AppMenuController> {
  const MenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Reset filters and refresh categories when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetFilters();
      controller.getCategoryList();
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            Helpers.isDesktop
                ? const AdminHeaderWidget(showBackButton: false)
                : const SizedBox.shrink(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: AnimatedShimmer(
                  child: AnimatedShimmer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        topActionWidget(),
                        verticalSpace10,
                        filterRow(),
                        verticalSpace10,
                        Expanded(
                          child: buildMenuList(),
                        ),
                        buildPagination(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget buildMenuList() {
    return Obx(() {
      if (controller.filteredMenuList.isEmpty) {
        return EmptyStateWidget(
          key: const ValueKey('empty'),
          imagePath: Assets.icons.emptyMenu.path,
          title: 'No Menu Items Found',
          subtitle: 'Start by adding your first menu item to get started',
        );
      }

      // Responsive layout using Wrap
      return LayoutBuilder(
        key: const ValueKey('menuList'),
        builder: (context, constraints) {
          final screenWidth = Get.width;
          const horizontalPadding = 36.0;
          const spacing = 8.0;

          int cardCount = (screenWidth / 280).floor();
          cardCount = cardCount > 0 ? cardCount : 1;

          final cardWidth =
              ((screenWidth - horizontalPadding - (spacing * (cardCount - 1))) /
                      cardCount)
                  .toDouble();

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: spacing,
                runSpacing: 8,
                children: controller.filteredMenuList.map((menuItem) {
                  return SizedBox(
                    width: cardWidth,
                    child: MenuItemCard(menuItem),
                  );
                }).toList(),
              ),
            ),
          );
        },
      );
    });
  }

  Widget filterRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          // Hide category filters ONLY if there are no categories and no total items
          // This allows filters to persist even if the current filtered view is empty
          if (controller.categories.isEmpty &&
              controller.totalMenuItemCount.value == 0) {
            return const SizedBox.shrink();
          }

          // Use totalMenuItemCount for "All" chip - this never changes with filters
          final totalCount = controller.totalMenuItemCount.value;

          return Row(
            children: [
              filterChip(
                AppStrings.all,
                controller.filterCategory.value == null,
                count: totalCount,
                onTap: () {
                  // Always allow clicking "All" to reset filters
                  if (controller.filterCategory.value != null) {
                    controller.filterCategory.value = null;
                    controller.applyFilters();
                  }
                },
              ),
              horizontalSpace10,
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.hardEdge,
                  child: Row(
                    children: controller.categories.map((cat) {
                      final isSelected =
                          controller.filterCategory.value?.id == cat.id;

                      final count = cat.menuItemCount ?? 0;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: filterChip(
                          cat.name ?? '',
                          isSelected,
                          count: count,
                          onTap: () {
                            // Toggle behavior: if already selected, deselect (set to null)
                            // This will automatically make "All" selected
                            if (isSelected) {
                              controller.filterCategory.value = null;
                            } else {
                              controller.filterCategory.value = cat;
                            }
                            controller.applyFilters();
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          );
        }),

        // Availability Filter - Only show if there are menu items
        Obx(() {
          // Hide availability filters ONLY if there are no categories and no total items
          if (controller.categories.isEmpty &&
              controller.totalMenuItemCount.value == 0) {
            return const SizedBox.shrink();
          }

          final options = [AppStrings.available, AppStrings.unavailable];

          return Column(
            children: [
              verticalSpace10,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: options.map((option) {
                    final isSelected =
                        controller.filterAvailability.value == option &&
                            controller.filterAvailability.value.isNotEmpty;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: filterChip(
                        option,
                        isSelected,
                        onTap: () {
                          if (isSelected) {
                            controller.filterAvailability.value = '';
                          } else {
                            controller.filterAvailability.value = option;
                          }

                          controller.applyFilters();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        })
      ],
    );
  }

  Widget filterChip(String label, bool isSelected,
      {int? count, required VoidCallback onTap}) {
    return HoverWidget(
      onTap: onTap,
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -4.0, 0.0))
              : Matrix4.identity(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.green : AppColors.grey200,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isHovered
                      ? [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.green.withOpacity(0.4)
                                : Colors.black12,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppColors.white : AppColors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (count != null)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.black87,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 1.5),
                      boxShadow: isHovered
                          ? [
                              const BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              )
                            ]
                          : [],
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
          ),
        );
      },
    );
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
        hintText: AppStrings.searchMenu,
        hintStyle: f14RegularLightGrey,
        suffixIcon: Icons.search,
        suffixIconColor: AppColors.grey,
        onTextChanged: controller.onSearch,
      ),
    );
  }

  Widget buildPagination() {
    return Obx(() {
      return AnimatedShimmer(
        child: CommonPaginationWidget(
          totalPage: controller.totalPage(),
          currentPage: controller.currentPage(),
          totalItem: controller.totalItem(),
          limit: controller.limit(),
          onPageChanged: (page) {
            controller.currentPage(page);
            controller.getMenuList();
          },
        ),
      );
    });
  }
}
