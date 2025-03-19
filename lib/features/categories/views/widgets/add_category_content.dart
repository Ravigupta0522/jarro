import 'package:vfoods/core/common/widgets/import_excel_dialog.dart';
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  AppStrings.addCategories,
                  style: f22SemiboldPrimary,
                ),
                const Spacer(),
                SizedBox(
                    width: 100,
                    height: 30,
                    child: PrimaryButton(
                        onPressed: () {
                          Get.dialog(ImportExcelDialog(
                            onFileSelected: (p0) {},
                            title: AppStrings.importCategoryExcel,
                          ));
                        },
                        text: AppStrings.import))
              ],
            ),
            verticalSpace20,
            const AppTextField(
              titleText: AppStrings.categoryName,
            ),
            verticalSpace20,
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
