import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';

class MenuFilterDrawer extends GetView<AppMenuController> {
  final VoidCallback? onClose;

  const MenuFilterDrawer({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: Helpers.isMobile ? Get.width * 0.85 : 400,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Column(
        children: [
          verticalSpace20,
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.filters.tr,
                  style: f18BoldBlack,
                ),
                IconButton(
                  onPressed: () {
                    onClose?.call();
                    // On mobile, get.back closes the drawer route.
                    // On desktop/web, onClose already handles closing the panel.
                    if (Helpers.isMobile) Get.back();
                  },
                  icon: const Icon(Icons.close, color: AppColors.black),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Body - Two Panel Layout
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Panel (Filter Types)
                Container(
                  width: 130, // Fixed width for mobile/desktop consistency
                  color: AppColors.background,
                  child: ListView.separated(
                    itemCount: controller.filterTypes.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 0),
                    itemBuilder: (context, index) {
                      final type = controller.filterTypes[index];
                      return Obx(() {
                        final isSelected =
                            controller.selectedFilterType.value == type;
                        return InkWell(
                          onTap: () =>
                              controller.selectedFilterType.value = type,
                          child: Container(
                            color: isSelected
                                ? AppColors.white
                                : Colors.transparent,
                            child: Row(
                              children: [
                                if (isSelected)
                                  Container(
                                    width: 4,
                                    height: 50,
                                    color: AppColors.primary,
                                  ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                    child: Text(
                                      type,
                                      style: isSelected
                                          ? f14SemiboldBlack
                                          : f14RegularGrey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),

                // Right Panel (Options)
                Expanded(
                  child: Container(
                    color: AppColors.white,
                    child: Obx(() {
                      final type = controller.selectedFilterType.value;
                      return _buildRightPanel(type);
                    }),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          // Bottom Buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.clearAllFilters();
                      onClose?.call();
                      if (Helpers.isMobile) Get.back();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.grey,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      AppStrings.clearFilter.tr,
                      style: f14SemiboldBlack,
                    ),
                  ),
                ),
                horizontalSpace10,
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.applyFilters();
                      controller
                          .scrollChipsToStart(); // scroll chip row to start
                      onClose?.call();
                      if (Helpers.isMobile) Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      AppStrings.apply.tr,
                      style: f14SemiboldWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightPanel(String type) {
    switch (type) {
      case 'Category':
        return Obx(() {
          // Reactive list rebuild when categories change
          if (controller.categories.isEmpty) {
            return Center(child: Text(AppStrings.noCategoriesFound.tr));
          }
          return ListView.builder(
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final cat = controller.categories[index];
              return Obx(() {
                final isSelected = controller.selectedCategories.contains(cat);
                return CheckboxListTile(
                  value: isSelected,
                  activeColor: AppColors.primary,
                  title: Text(cat.name ?? '', style: f14RegularBlack),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                  onChanged: (val) => controller.toggleCategory(cat),
                );
              });
            },
          );
        });
      case 'Availability':
        final options = [AppStrings.available.tr, AppStrings.unavailable.tr];
        return ListView.builder(
            itemCount: options.length,
            itemBuilder: (context, index) {
              final opt = options[index];
              return Obx(() {
                final isSelected =
                    controller.selectedAvailability.contains(opt);
                return CheckboxListTile(
                  value: isSelected,
                  activeColor: AppColors.primary,
                  title: Text(opt, style: f14RegularBlack),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                  onChanged: (val) => controller.toggleAvailability(opt),
                );
              });
            });
      case 'Price':
        return ListView.builder(
            itemCount: controller.priceOptions.length,
            itemBuilder: (context, index) {
              final opt = controller.priceOptions[index];
              return Obx(() {
                final isSelected = controller.selectedPriceRanges.contains(opt);
                return CheckboxListTile(
                  value: isSelected,
                  activeColor: AppColors.primary,
                  title: Text(opt, style: f14RegularBlack),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                  onChanged: (val) => controller.togglePrice(opt),
                );
              });
            });
      case 'Rating':
        return ListView.builder(
            itemCount: controller.ratingOptions.length,
            itemBuilder: (context, index) {
              final opt = controller.ratingOptions[index];
              return Obx(() {
                final isSelected = controller.selectedRatings.contains(opt);
                return CheckboxListTile(
                  value: isSelected,
                  activeColor: AppColors.primary,
                  title: Text(opt, style: f14RegularBlack),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                  onChanged: (val) => controller.toggleRating(opt),
                );
              });
            });
      case 'Preparation Time':
        return ListView.builder(
            itemCount: controller.prepTimeOptions.length,
            itemBuilder: (context, index) {
              final opt = controller.prepTimeOptions[index];
              return Obx(() {
                final isSelected = controller.selectedPrepTimes.contains(opt);
                return CheckboxListTile(
                  value: isSelected,
                  activeColor: AppColors.primary,
                  title: Text(opt, style: f14RegularBlack),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                  onChanged: (val) => controller.togglePrepTime(opt),
                );
              });
            });
      default:
        return const SizedBox.shrink();
    }
  }
}
