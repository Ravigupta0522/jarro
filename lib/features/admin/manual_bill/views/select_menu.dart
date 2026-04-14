import 'package:vfoods/core/common/widgets/filter_chip_widget.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/mobile_view_cart_bar.dart';
import 'package:vfoods/features/admin/manual_bill/views/desktop_cart.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/manual_menu_card.dart';

class ManualBillingMenuScreen extends GetView<ManualBillController> {
  const ManualBillingMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetFilters();
    });

    return LayoutBuilder(builder: (context, constraints) {
      return AppScaffold(
          backgroundColor: AppColors.white,
          body: Column(
            children: [
              if (Helpers.isDesktop) const AdminHeaderWidget(),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _buildSearchBar(),
                          _buildCategoryList(),
                          Expanded(child: _buildMenuGrid()),
                        ],
                      ),
                    ),
                    if (Helpers.isDesktop) _buildRightCartPanel(),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar:
              Helpers.isMobile ? const MobileViewCartBar() : null);
    });
  }

  // ---------------------------------------------------------------------------
  // 🔵 2. SEARCH BAR
  // ---------------------------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        height: 50,
        child: TextField(
          controller: controller.searchController,
          onChanged: controller.onSearchChanged,
          decoration: InputDecoration(
            hintText: AppStrings.searchMenu.tr,
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 🔵 3. CATEGORY LIST
  // ---------------------------------------------------------------------------
  Widget _buildCategoryList() {
    return Obx(() {
      if (controller.foodCategoryList.isEmpty) return const SizedBox();

      final selectedId = controller.selectedCategoryId.value;

      return SizedBox(
        height: 50,
        child: ListView.separated(
          key: ValueKey(selectedId),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.foodCategoryList.length + 1,
          separatorBuilder: (_, __) => horizontalSpace8,
          itemBuilder: (context, index) {
            String? catId;
            String catName;
            int itemCount = 0;

            if (index == 0) {
              catId = '';
              catName = AppStrings.all.tr;
              itemCount = controller.totalMenuItemCount.value;
            } else {
              final cat = controller.foodCategoryList[index - 1];
              catId = cat.id;
              catName = (cat.name ?? AppStrings.empty.tr).capitalizeFirstLetter();
              itemCount = controller.categoryCounts[catId] ?? 0;
            }

            final isSelected = selectedId == catId;

            return CategoryFilterChip(
              label: catName,
              isSelected: isSelected,
              count: itemCount,
              selectedColor: AppColors.green,
              onTap: () => controller.selectCategory(catId, catName),
            );
          },
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 🔵 3. MENU GRID
  // ---------------------------------------------------------------------------

  Widget _buildMenuGrid() {
    return Obx(() {
      // Show loading indicator while fetching menu
      if (controller.loading.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (controller.menuList.isEmpty) {
        return Center(child: Text(AppStrings.noItemFound.tr));
      }

      final cardWidth = Helpers.isMobile ? (Helpers.width - 48) / 2 : 150.0;

      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.start,
            spacing: 12,
            runSpacing: 12,
            children: controller.menuList.map((item) {
              return ManualMenuCard(
                  item: item, controller: controller, width: cardWidth);
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildRightCartPanel() {
    return const DesktopCartWidget();
  }
}
