import 'package:vfoods/core/helpers/exports.dart';

class AddTableContent extends GetView<CategoriesController> {
  const AddTableContent({super.key});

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
                  AppStrings.addtables,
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
              titleText: AppStrings.tablename,
            ),
            verticalSpace10,
            const AppTextField(
              titleText: AppStrings.tableCapacity,
            ),
            verticalSpace10,
            const AppTextField(
              titleText: AppStrings.tableLocation,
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
