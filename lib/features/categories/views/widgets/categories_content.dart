import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/categories/views/add_categories.dart';
import 'category_card.dart';

class CategoriesContent extends GetView<CategoriesController> {
  const CategoriesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (Helpers.isDesktop) const TopHeaderWidget(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                topActionWidget(),
                verticalSpace20,
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: Obx(() => controller.loading()
                          ? Center(child: Helpers.getLoadingWidget())
                          : Obx(() {
                              return Wrap(
                                  alignment: Helpers.isDesktop
                                      ? WrapAlignment.start
                                      : WrapAlignment.spaceEvenly,
                                  runSpacing: 10,
                                  children: controller.categories
                                      .map((e) => CategoryCard(
                                            category: e,
                                          ))
                                      .toList());
                            })),
                    ),
                  ),
                ),
                Obx(() => CommonPaginationWidget(
                      totalPage: controller.totalPage(),
                      currentPage: controller.currentPage(),
                      totalItem: controller.totalItem(),
                      limit: controller.limit(),
                      onPageChanged: (page) {
                        controller.currentPage(page);
                        controller.getCategoryList();
                      },
                    )),
              ],
            ),
          ),
        )
        /*  Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                topActionWidget(),
                verticalSpace20,
                Spacer(),
            
              
              ],
            ),
          ),
        ),*/
      ],
    );
  }

  Row topActionWidget() {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            textEditingController: controller.searchController,
            hintText: AppStrings.categoryTextfield,
            hintStyle: f14RegularLightGrey,
            suffixIcon: Icons.search,
            suffixIconColor: Colors.grey,
            onTextChanged: controller.onSearchChanged,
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
