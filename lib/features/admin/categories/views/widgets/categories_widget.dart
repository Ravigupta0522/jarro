import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/categories/views/widgets/add_category_widget.dart';
import 'category_card_widget.dart';

class CategoriesWidget extends GetView<CategoriesController> {
  const CategoriesWidget({super.key});

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    topActionWidget(),
                    verticalSpace10,
                    Expanded(
                      child: Obx(() {
                        if (controller.loading.value) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        // Wrap content in SingleChildScrollView
                        return SingleChildScrollView(
                          child: Builder(builder: (context) {
                            if (controller.categories.isEmpty) {
                              return EmptyStateWidget(
                                imagePath: Assets.icons.emptyState.path,
                                title: AppStrings.noCategoriesFound.tr,
                                subtitle: AppStrings.createFirstCategory.tr,
                              );
                            } else {
                              return LayoutBuilder(
                                  builder: (context, constraints) {
                                double spacing = 12;
                                double minCardWidth = 150;
                                int crossAxisCount =
                                    (constraints.maxWidth / minCardWidth)
                                        .floor();
                                if (crossAxisCount < 2) crossAxisCount = 2;

                                double totalSpacing =
                                    (crossAxisCount - 1) * spacing;
                                double cardWidth =
                                    (constraints.maxWidth - totalSpacing) /
                                        crossAxisCount;

                                // Ensure width is not negative (edge case)
                                if (cardWidth < 0) {
                                  cardWidth = constraints.maxWidth;
                                }

                                return Align(
                                  alignment: Alignment.topLeft,
                                  child: Wrap(
                                    alignment: WrapAlignment.start,
                                    runSpacing: spacing,
                                    spacing: spacing,
                                    children: controller.categories
                                        .map((e) => CategoryCardWidget(
                                              key: ValueKey(e.id),
                                              category: e,
                                              width: cardWidth,
                                            ))
                                        .toList(),
                                  ),
                                );
                              });
                            }
                          }),
                        );
                      }),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Obx(
                        () => CommonPaginationWidget(
                          totalPage: controller.totalPage.value,
                          currentPage: controller.currentPage.value,
                          totalItem: controller.totalItem.value,
                          limit: controller.limit.value,
                          onPageChanged: (page) {
                            controller.currentPage(page);
                            controller.getCategoryList();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        );
      }),
    );
  }

  Row topActionWidget() {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            hintText: AppStrings.categoryTextfield.tr,
            hintStyle: f14RegularLightGrey,
            suffixIcon: Icons.search,
            suffixIconColor: Colors.grey,
            onTextChanged: controller.onSearch,
          ),
        ),
        horizontalSpace10,
        ActionButtonWidget(
          onPressed: () {
            controller.resetController();
            Get.to(() => const AddCategoriesScreen());
          },
          buttonText: AppStrings.addCategories.tr,
        ),
      ],
    );
  }
}
