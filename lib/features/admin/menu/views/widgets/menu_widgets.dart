import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_filter_drawer.dart';

class MenuWidget extends GetView<AppMenuController> {
  MenuWidget({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    // Reset filters and refresh categories when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetFilters();
      controller.selectedFilterType.value = 'Category';
      controller.getCategoryList();
    });

    return Scaffold(
      key: _scaffoldKey,
      drawer: const MenuFilterDrawer(),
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
                        const SizedBox.shrink(),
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
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredMenuList.isEmpty) {
        return EmptyStateWidget(
          key: const ValueKey('empty'),
          imagePath: Assets.icons.emptyMenu.path,
          title: AppStrings.noMenuItemsFound,
          subtitle: AppStrings.startAddingMenuItem,
        );
      }

      // Responsive layout using Wrap
      return LayoutBuilder(
        key: const ValueKey('menuList'),
        builder: (context, constraints) {
          final screenWidth = Get.width;
          const horizontalPadding = 36.0;
          const spacing = 8.0;

          int cardCount = Helpers.isMobile ? 2 : (screenWidth / 280).floor();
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
    return Obx(() {
      if (controller.categories.isEmpty &&
          controller.totalMenuItemCount.value == 0) {
        return const SizedBox.shrink();
      }
      final totalCount = controller.totalMenuItemCount.value;

      final isFilterActive = controller.selectedCategories.isNotEmpty ||
          controller.selectedAvailability.isNotEmpty ||
          controller.selectedPriceRanges.isNotEmpty ||
          controller.selectedRatings.isNotEmpty ||
          controller.selectedPrepTimes.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Desktop Availability Filter
          if (!Helpers.isMobile) ...[
            Row(
              children: [
                Text(
                  "Availability: ",
                  style: f14SemiboldBlack,
                ),
                horizontalSpace10,
                filterChip(
                  AppStrings.all,
                  controller.selectedAvailability.isEmpty,
                  onTap: () {
                    controller.selectedAvailability.clear();
                    controller.applyFilters(showLoader: false);
                  },
                ),
                const SizedBox(width: 8),
                filterChip(
                  AppStrings.available,
                  controller.selectedAvailability
                      .contains(AppStrings.available),
                  onTap: () {
                    controller.toggleAvailability(AppStrings.available);
                    controller.applyFilters(showLoader: false);
                  },
                ),
                const SizedBox(width: 8),
                filterChip(
                  AppStrings.unavailable,
                  controller.selectedAvailability
                      .contains(AppStrings.unavailable),
                  onTap: () {
                    controller.toggleAvailability(AppStrings.unavailable);
                    controller.applyFilters(showLoader: false);
                  },
                ),
              ],
            ),
            verticalSpace10,
          ],

          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.hardEdge,
                  child: Row(
                    children: [
                      // "All" Chip
                      filterChip(
                        AppStrings.all,
                        controller.selectedCategories.isEmpty,
                        count: totalCount,
                        onTap: () {
                          if (controller.selectedCategories.isNotEmpty) {
                            controller.selectedCategories.clear();
                            controller.applyFilters();
                          }
                        },
                      ),
                      if (Helpers.isMobile) ...[
                        InkWell(
                          onTap: () {
                            _scaffoldKey.currentState?.openDrawer();
                          },
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(20),
                              border: isFilterActive
                                  ? Border.all(
                                      color: AppColors.primary, width: 1.5)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.tune, // or Icons.filter_list
                                  size: 18,
                                  color: isFilterActive
                                      ? AppColors.primary
                                      : AppColors.black,
                                ),
                                horizontalSpace5,
                                Text(
                                  "Filter",
                                  style: isFilterActive
                                      ? f14SemiboldBlack.copyWith(
                                          color: AppColors.primary)
                                      : f14SemiboldBlack,
                                ),
                              ],
                            ),
                          ),
                        ),
                        horizontalSpace10,
                      ],

                      horizontalSpace8,
                      // Categories Chips
                      ...controller.categories.map((cat) {
                        final isSelected =
                            controller.selectedCategories.contains(cat);
                        final count = cat.menuItemCount ?? 0;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: filterChip(
                            cat.name ?? '',
                            isSelected,
                            count: count,
                            onTap: () {
                              controller.toggleCategory(cat);
                              controller.applyFilters();
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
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
                  color: isSelected ? AppColors.green : AppColors.background,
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
                  style: isSelected ? f14SemiboldWhite : f14SemiboldBlack,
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
                      style: f10boldWhite,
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
