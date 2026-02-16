import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_filter_drawer.dart';

class MenuWidget extends GetView<AppMenuController> {
  MenuWidget({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ================= INIT =================

  void _initData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetFilters();
      controller.selectedFilterType.value = 'Category';
      controller.getCategoryList();
    });
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    _initData();

    return Scaffold(
      key: _scaffoldKey,
      drawer: const MenuFilterDrawer(),
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _buildHeader(),
          _buildBody(),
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

  // ================= BODY =================

  Widget _buildBody() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: AnimatedShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopActions(),
              verticalSpace10,
              _buildFilterSection(),
              verticalSpace10,
              Expanded(child: _buildMenuList()),
              _buildPagination(),
            ],
          ),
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

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!Helpers.isMobile) ...[
            _buildAvailabilityFilter(),
            verticalSpace10,
          ],
          _buildCategoryFilterRow(),
        ],
      );
    });
  }

  Widget _buildAvailabilityFilter() {
    return Row(
      children: [
        const Text("Availability: ", style: f14SemiboldBlack),
        horizontalSpace10,
        _filterChip(AppStrings.all, controller.selectedAvailability.isEmpty,
            onTap: () {
          controller.selectedAvailability.clear();
          controller.applyFilters(showLoader: false);
        }),
        horizontalSpace8,
        _filterChip(AppStrings.available,
            controller.selectedAvailability.contains(AppStrings.available),
            onTap: () {
          controller.toggleAvailability(AppStrings.available);
          controller.applyFilters(showLoader: false);
        }),
        horizontalSpace8,
        _filterChip(AppStrings.unavailable,
            controller.selectedAvailability.contains(AppStrings.unavailable),
            onTap: () {
          controller.toggleAvailability(AppStrings.unavailable);
          controller.applyFilters(showLoader: false);
        }),
      ],
    );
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
          if (Helpers.isMobile) _buildMobileFilterButton(),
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

  Widget _buildMobileFilterButton() {
    return InkWell(
      onTap: () => _scaffoldKey.currentState?.openDrawer(),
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
          final screenWidth = Get.width;
          const spacing = 8.0;

          int cardCount = Helpers.isMobile ? 2 : (screenWidth / 280).floor();
          cardCount = cardCount > 0 ? cardCount : 1;

          final cardWidth =
              (screenWidth - (spacing * (cardCount - 1))) / cardCount;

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
