import 'package:vfoods/core/helpers/exports.dart';

class AddCategoryContent extends GetView<CategoriesController> {
  const AddCategoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      if (Helpers.isDesktop) const TopHeaderWidget(),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text(
              AppStrings.addCategories,
              style: f22SemiboldPrimary,
            ),
            const AppTextField(
              titleText: AppStrings.categoryName,
            ),
            PrimaryButton(onPressed: () {}, text: AppStrings.save)
          ],
        ),
      )
    ]);
  }
}
