import 'package:vfoods/core/common/widgets/import_file_widget.dart';
import 'package:vfoods/core/helpers/exports.dart';

class AddCategoryContent extends GetView<CategoriesController> {
  const AddCategoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isUpdate =
        controller.selectedCategory.value != null; // condition for update/add

    return ListView(children: [
      if (Helpers.isDesktop) const AdminHeaderWidget(),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            topActionButtons(isUpdate),
            verticalSpace20,
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 20,
              runSpacing: 20,
              children: [
                AppTextField(
                  titleText: AppStrings.categoryName,
                  autoFocus: true,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  textInputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9 ]'))
                  ],
                  onEditComplete: onSave,
                  hintText: AppStrings.categoryName,
                  textEditingController: controller.categoryNameController,
                ),
                PrimaryButton(
                  onPressed: onSave,
                  text: isUpdate ? AppStrings.update : AppStrings.add,
                )
              ],
            ),
          ],
        ),
      )
    ]);
  }

  void onSave() {
    if (validate()) {
      isEdit ? controller.editCategory() : controller.createCategory();
    }
  }

  bool get isEdit => controller.selectedCategory.value != null;

  bool validate() {
    if (controller.categoryNameController.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterCategoryname);
      return false;
    }

    return true;
  }

  Row topActionButtons(bool isUpdate) {
    return Row(
      children: [
        Expanded(
          child: Text(
            isUpdate ? AppStrings.update : AppStrings.add,
            style: f22SemiboldPrimary,
          ),
        ),
        SizedBox(
          width: 150,
          height: 30,
          child: PrimaryButton(
            onPressed: () {},
            text: AppStrings.downloadExcelSample,
          ),
        ),
        horizontalSpace10,
        SizedBox(
          width: 100,
          height: 30,
          child: PrimaryButton(
              onPressed: () {
                Get.dialog(
                  Dialog(
                    child: ImportFileWidget(
                      height: 300,
                      width: 300,
                      onConfirm: (p0) {
                        if (p0 != null) {
                          controller.selectedFiles.add(p0);
                          controller.createCategoryBulkUpload();
                        }
                      },
                      allowedExtensions: const [
                        "xlsx",
                        "xls",
                      ],
                      isActionButtonRequired: true,
                      isFileDetailVisible: false,
                      title: AppStrings.importCategoryExcel,
                    ),
                  ),
                );
              },
              text: AppStrings.import),
        ),
      ],
    );
  }
}
