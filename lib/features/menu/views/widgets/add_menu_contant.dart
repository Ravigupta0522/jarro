import 'package:vfoods/core/helpers/exports.dart';

class AddMenuContant extends GetView<CategoriesController> {
  const AddMenuContant({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      if (Helpers.isDesktop) const TopHeaderWidget(),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  AppStrings.addMenu,
                  style: f22SemiboldPrimary,
                ),
                const Spacer(),
                SizedBox(
                    width: 100,
                    height: 30,
                    child: PrimaryButton(
                        onPressed: () {}, text: AppStrings.import))
              ],
            ),
            verticalSpace20,
            const AppTextField(
              titleText: AppStrings.menuItemName,
            ),
            verticalSpace10,
            const AppTextField(
              titleText: AppStrings.foodPrize,
            ),
            verticalSpace10,
            const AppTextField(
              titleText: AppStrings.foodBio,
            ),
            verticalSpace10,
            const AppTextField(
              titleText: AppStrings.foodStatus,
            ),
            verticalSpace10,
            const AppTextField(titleText: AppStrings.tableStatus),
            verticalSpace10,
            PrimaryButton(
                onPressed: () {
                  Get.back();
                },
                text: AppStrings.save)
          ],
        ),
      )
    ]);
  }
}
