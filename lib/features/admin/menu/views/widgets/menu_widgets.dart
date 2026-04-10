import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_filter_drawer.dart';

class MenuWidget extends GetView<AppMenuController> {
  const MenuWidget({super.key});

  void _toggleFilter() {
    if (Helpers.isMobile) {
      controller.scaffoldKey.currentState?.openDrawer();
    } else {
      controller.isFilterOpen.value = !controller.isFilterOpen.value;
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered
    try {
      Get.find<AppMenuController>();
    } catch (e) {
      Get.put(AppMenuController(), permanent: true);
    }

    // controller.menuScreenInitialized lives in the permanent controller —
    // survives every widget rebuild (keyboard, MediaQuery, parent setState, etc.)
    if (!controller.menuScreenInitialized) {
      controller.menuScreenInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.isRegistered<AppMenuController>()) {
          controller.resetFilters();
          controller.selectedFilterType.value = 'Category';
          controller.getCategoryList();
          controller.getMenuList();
        }
      });
    }

    return Scaffold(
      key: controller.scaffoldKey,
      drawer: Helpers.isMobile ? const MenuFilterDrawer() : null,
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Helpers.isDesktop ? _buildDesktopBody() : _buildMobileBody(),
          ),
        ],
      ),
    );
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    return Helpers.isDesktop
        ? const AdminHeaderWidget(showBackButton: false)
        : const SizedBox.shrink();
  }

  // ================= DESKTOP BODY WITH SLIDING FILTER =================

  Widget _buildDesktopBody() {
    return Obx(() {
      return Stack(
        children: [
          _buildMainContent(),
          if (controller.isFilterOpen.value)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => controller.isFilterOpen.value = false,
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                ),
              ),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            left: controller.isFilterOpen.value ? 0 : -400,
            top: 0,
            bottom: 0,
            width: 400,
            child: Material(
              elevation: 8,
              child: MenuFilterDrawer(
                  onClose: () => controller.isFilterOpen.value = false),
            ),
          ),
        ],
      );
    });
  }

  // ================= MOBILE BODY =================

  Widget _buildMobileBody() {
    return _buildMainContent();
  }

  // ================= MAIN CONTENT =================

  Widget _buildMainContent() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Helpers.isDesktop ? 24 : 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpace10,
          _buildTopActions(),
          verticalSpace10,
          _buildFilterSection(),
          verticalSpace10,
          Expanded(child: _buildMenuList()),
          _buildPagination(),
          verticalSpace10,
        ],
      ),
    );
  }

  // ================= TOP ACTIONS =================

  Widget _buildTopActions() {
    return Row(
      children: [
        _buildSearchBar(),
        horizontalSpace10,
        _buildAddButton(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Expanded(
      child: AppTextField(
        // controller.searchController is permanent — survives GetView rebuilds.
        // This keeps keyboard stable when MediaQuery (keyboard inset) changes.
        textEditingController: controller.searchController,
        hintText: AppStrings.searchMenu.tr,
        hintStyle: f14RegularLightGrey,
        suffixIcon: Icons.search,
        suffixIconColor: AppColors.grey,
        onTextChanged: controller.onSearch,
      ),
    );
  }

  Widget _buildAddButton() {
    return ActionButtonWidget(
      onPressed: () {
        Get.to(() => const AddMenuScreen());
      },
      buttonText: AppStrings.addMenu.tr,
    );
  }

  // ================= FILTER SECTION =================

  Widget _buildFilterSection() {
    return Obx(() {
      if (controller.categories.isEmpty &&
          controller.totalMenuItemCount.value == 0) {
        return const SizedBox.shrink();
      }
      return _buildCategoryFilterRow();
    });
  }

  Widget _buildCategoryFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: controller
          .categoryChipScrollController, // ← scroll controller attached
      child: Obx(
        () {
          // Read totalCount INSIDE Obx so it stays reactive
          final totalCount = controller.totalMenuItemCount.value;

          // Selected categories first → always visible near start without scrolling
          final sortedCategories = [
            ...controller.categories
                .where((c) => controller.selectedCategories.contains(c)),
            ...controller.categories
                .where((c) => !controller.selectedCategories.contains(c)),
          ];

          return Row(
            children: [
              _filterChip(
                AppStrings.all.tr,
                controller.selectedCategories.isEmpty,
                count: totalCount,
                onTap: () {
                  controller.selectedCategories.clear();
                  controller.applyFilters();
                  controller.scrollChipsToStart(); // scroll back to start
                },
              ),
              horizontalSpace8,
              _buildFilterButton(),
              horizontalSpace8,
              ...sortedCategories.map((cat) {
                final isSelected = controller.selectedCategories.contains(cat);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _filterChip(
                    cat.name ?? '',
                    isSelected,
                    count: cat.menuItemCount ?? 0,
                    onTap: () {
                      controller.toggleCategory(cat);
                      controller.applyFilters();
                      controller.scrollChipsToStart(); // scroll back to start
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterButton() {
    return Obx(() {
      final isActive = controller.hasActiveFilters;
      return InkWell(
        onTap: _toggleFilter,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isActive ? AppColors.green : AppColors.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.tune,
                  size: 18,
                  color: isActive ? AppColors.white : AppColors.black),
              const SizedBox(width: 5),
              Text(
                "Filter",
                style: isActive ? f12SemiboldWhite : f12SemiboldGrey,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _filterChip(String label, bool isSelected,
      {int? count, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.green : AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: isSelected ? f12SemiboldWhite : f12SemiboldGrey,
            ),
          ),
          if (count != null)
            Positioned(
              top: -2,
              right: -6,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: AppColors.black60,
                  shape: BoxShape.circle,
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
  }

  // ================= MENU LIST =================

  Widget _buildMenuList() {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredMenuList.isEmpty) {
        return EmptyStateWidget(
          imagePath: Assets.icons.emptyMenu.path,
          title: AppStrings.noMenuItemsFound.tr,
          subtitle: AppStrings.startAddingMenuItem.tr,
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          const spacing = 8.0;
          const horizontalPadding = 36.0;

          int cardCount;
          double cardWidth = 0.0;

          if (Helpers.isMobile) {
            const minCardWidth = 140.0;
            cardCount =
                ((availableWidth + spacing) / (minCardWidth + spacing)).floor();
            cardCount = cardCount.clamp(2, 3);
          } else {
            const minCardWidth = 200.0;
            const maxCardWidth = 250.0;

            cardCount = ((availableWidth - horizontalPadding + spacing) /
                    (minCardWidth + spacing))
                .floor();
            cardCount = cardCount > 0 ? cardCount : 1;

            cardWidth = (availableWidth -
                    horizontalPadding -
                    (spacing * (cardCount - 1))) /
                cardCount;

            if (cardWidth < minCardWidth) {
              cardWidth = minCardWidth;
              cardCount = 1;
            } else if (cardWidth > maxCardWidth) {
              cardWidth = maxCardWidth;
            }
          }

          if (Helpers.isMobile) {
            cardWidth =
                (availableWidth - (spacing * (cardCount - 1))) / cardCount;
          }

          return SingleChildScrollView(
            child: Wrap(
              spacing: spacing,
              runSpacing: 8,
              children: controller.filteredMenuList.map((menuItem) {
                return SizedBox(
                  width: cardWidth,
                  child: MenuItemCard(menuItem),
                );
              }).toList(),
            ),
          );
        },
      );
    });
  }

  // ================= PAGINATION =================

  Widget _buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage(),
        currentPage: controller.currentPage(),
        totalItem: controller.totalItem(),
        limit: controller.limit(),
        itemName: "items",
        onPageChanged: (page) {
          Helpers.hideKeyboard();
          controller.currentPage(page);
          controller.getMenuList();
        },
      );
    });
  }
}
