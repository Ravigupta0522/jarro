import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_filter_drawer.dart';

class MenuWidget extends GetView<AppMenuController> {
  MenuWidget({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final RxBool _isFilterOpen = false.obs;
  static bool _isInitialized = false;

  void _toggleFilter() {
    if (Helpers.isMobile) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      _isFilterOpen.value = !_isFilterOpen.value;
    }
  }

  void _closeFilter() {
    _isFilterOpen.value = false;
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized
    try {
      Get.find<AppMenuController>();
    } catch (e) {
      Get.put(AppMenuController(), permanent: true);
    }

    // Load data only once when widget is first built
    if (!_isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.isRegistered<AppMenuController>()) {
          controller.resetFilters();
          controller.selectedFilterType.value = 'Category';
          controller.getCategoryList();
          controller.getMenuList();
          _isInitialized = true;
        }
      });
    }

    return Scaffold(
      key: _scaffoldKey,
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
          // Main Content
          _buildMainContent(),

          // Barrier (when filter is open) - BEHIND filter panel
          if (_isFilterOpen.value)
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeFilter,
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                ),
              ),
            ),

          // Filter Panel (slides from left) - ON TOP of barrier
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            left: _isFilterOpen.value ? 0 : -400,
            top: 0,
            bottom: 0,
            width: 400,
            child: Material(
              elevation: 8,
              child: MenuFilterDrawer(onClose: _closeFilter),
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
    return Expanded(
      child: Padding(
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
        hintText: AppStrings.searchMenu,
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
      buttonText: AppStrings.addMenu,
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
    final totalCount = controller.totalMenuItemCount.value;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip(
            AppStrings.all,
            controller.selectedCategories.isEmpty,
            count: totalCount,
            onTap: () {
              controller.selectedCategories.clear();
              controller.applyFilters();
            },
          ),
          horizontalSpace8,
          _buildFilterButton(),
          ...controller.categories.map((cat) {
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
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterButton() {
    return InkWell(
      onTap: _toggleFilter,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          children: [
            Icon(Icons.tune, size: 18),
            SizedBox(width: 5),
            Text("Filter"),
          ],
        ),
      ),
    );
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
          title: AppStrings.noMenuItemsFound,
          subtitle: AppStrings.startAddingMenuItem,
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          // Use constraints.maxWidth for accurate available width
          final availableWidth = constraints.maxWidth;
          const spacing = 8.0;
          const horizontalPadding = 36.0; // 18px on each side

          int cardCount;
          double cardWidth = 0.0;

          if (Helpers.isMobile) {
            // For mobile, calculate based on available width
            // Minimum card width of 140px for mobile
            const minCardWidth = 140.0;
            cardCount =
                ((availableWidth + spacing) / (minCardWidth + spacing)).floor();
            // Ensure at least 2 and at most 3 cards per row on mobile
            cardCount = cardCount.clamp(2, 3);
          } else {
            // For desktop, use constraints.maxWidth instead of Get.width
            const minCardWidth = 200.0;
            const maxCardWidth = 250.0;

            // Calculate how many cards can fit
            cardCount = ((availableWidth - horizontalPadding + spacing) /
                    (minCardWidth + spacing))
                .floor();
            cardCount = cardCount > 0 ? cardCount : 1;

            // Calculate card width
            cardWidth = (availableWidth -
                    horizontalPadding -
                    (spacing * (cardCount - 1))) /
                cardCount;

            // Ensure card width is within bounds
            if (cardWidth < minCardWidth) {
              cardWidth = minCardWidth;
              cardCount = 1;
            } else if (cardWidth > maxCardWidth) {
              cardWidth = maxCardWidth;
            }
          }

          // For mobile, calculate card width after determining card count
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
        onPageChanged: (page) {
          controller.currentPage(page);
          controller.getMenuList();
        },
      );
    });
  }
}
