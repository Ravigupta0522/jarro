import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/categories/views/add_categories.dart';
import 'category_card.dart';

class CategoriesContent extends GetView<CategoriesController> {
  const CategoriesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const TopHeaderWidget(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              topActionWidget(),
              verticalSpace20,
              SizedBox(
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
              )
            ],
          ),
        ),
      ],
    );
  }

  Row topActionWidget() {
    return Row(
      children: [
        const Expanded(
          child: AppTextField(
            hintText: AppStrings.categoryTextfield,
            hintStyle: f14RegularLightGrey,
            suffixIcon: Icons.search,
            suffixIconColor: Colors.grey,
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
