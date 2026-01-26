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
                      child: SingleChildScrollView(
                        child: Obx(() {
                          if (controller.categories.isEmpty) {
                            return EmptyStateWidget(
                              imagePath: Assets.icons.emptyState.path,
                              title: 'No Categories Found',
                              subtitle:
                                  'Create your first category to organize your menu items',
                            );
                          } else {
                            return AnimatedShimmer(
                              isLoading: controller.loading.value,
                              index: 0,
                              child: LayoutBuilder(
                                  builder: (context, constraints) {
                                final isDesktop = constraints.maxWidth > 900;
                                final isTablet = constraints.maxWidth > 600 &&
                                    constraints.maxWidth <= 900;
                                final double cardWidth = isDesktop
                                    ? 280
                                    : isTablet
                                        ? (constraints.maxWidth - 12) /
                                            2 // 2 columns
                                        : constraints.maxWidth; // 1 column

                                return Align(
                                  alignment: Alignment.topLeft,
                                  child: Wrap(
                                    alignment: WrapAlignment.start,
                                    runSpacing: 12,
                                    spacing: 12,
                                    children: controller.categories
                                        .map((e) => CategoryCardWidget(
                                              key: ValueKey(e.id),
                                              width: cardWidth,
                                              category: e,
                                            ))
                                        .toList(),
                                  ),
                                );
                              }),
                            );
                          }
                        }),
                      ),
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
            hintText: AppStrings.categoryTextfield,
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
          buttonText: AppStrings.addCategories,
        ),
      ],
    );
  }
}
