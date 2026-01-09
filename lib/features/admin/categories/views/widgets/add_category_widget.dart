import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/import_file_widget.dart';

class AddCategoriesScreen extends GetView<CategoriesController> {
  const AddCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) {
          await Future.delayed(const Duration(milliseconds: 300));
          controller.resetController();
        }
      },
      child: AppScaffold(
        backgroundColor: AppColors.white,
        body: ListView(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AnimatedShimmer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    topActionButtons(),
                    verticalSpace20,
                    Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      alignment: WrapAlignment.start,
                      children: [
                        SizedBox(
                          width: Helpers.isDesktop ? 400 : double.infinity,
                          child: nameTextfield(),
                        ),
                        SizedBox(
                          width: Helpers.isDesktop ? 400 : double.infinity,
                          child: customFilePicker(),
                        ),
                      ],
                    ),
                    verticalSpace20,
                    SizedBox(
                      width: Helpers.isDesktop ? 150 : double.infinity,
                      child: Obx(
                        () => PrimaryButton(
                          onPressed: onSave,
                          text: isEdit ? AppStrings.update : AppStrings.save,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppTextField nameTextfield() {
    return AppTextField(
      titleText: AppStrings.categoryName,
      autoFocus: true,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      textInputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9 ]')),
      ],
      onEditComplete: onSave,
      hintText: AppStrings.categoryName,
      textEditingController: controller.categoryNameController,
    );
  }

  /// 🔹 Save handler
  void onSave() {
    if (validate()) {
      isEdit ? controller.updateCategory() : controller.createCategory();
    }
  }

  bool get isEdit => controller.selectedCategory.value != null;

  /// 🔹 Validation
  bool validate() {
    if (controller.categoryNameController.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterCategoryname);
      return false;
    }
    if (controller.selectedFile.value == null) {
      Helpers.showSnackBar(AppStrings.selectCategoryImage);
      return false;
    }
    return true;
  }

  /// 🔹 Top buttons (Download & Import)
  Row topActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Obx(
          () => Expanded(
            child: Text(
              isEdit ? AppStrings.updateCategory : AppStrings.addCategories,
              style: f22SemiboldPrimary,
            ),
          ),
        ),
        // SizedBox(
        //   width: 150,
        //   height: 30,
        //   child: PrimaryButton(
        //     onPressed: () {},
        //     text: AppStrings.downloadExcelSample,
        //   ),
        // ),
        // horizontalSpace10,
        // SizedBox(
        //   width: 100,
        //   height: 30,
        //   child: PrimaryButton(
        //     onPressed: openImportDialog,
        //     text: AppStrings.import,
        //   ),
        // ),
      ],
    );
  }

  /// 🔹 Open Import Excel Dialog
  void openImportDialog() {
    Get.dialog(
      AnimatedShimmer(
        child: Dialog(
          child: ImportFileWidget(
            height: 300,
            width: 300,
            onConfirm: (file) {
              if (file != null) {
                controller.selectedFile.value = file;
                controller.createCategoryBulkUpload();
              }
            },
            allowedExtensions: const ["xlsx", "xls"],
            isActionButtonRequired: true,
            isFileDetailVisible: false,
            title: AppStrings.importCategoryExcel,
          ),
        ),
      ),
    );
  }

  /// 🔹 File Picker Widget
  Widget customFilePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.categoryImage, style: f14RegularBlack),
        verticalSpace8,
        Obx(() {
          // Decide which filename to show
          final fileName = controller.selectedFile.value?.name ??
              (controller.existingImageUrl.value.isNotEmpty
                  ? controller.existingImageUrl.value.split('/').last
                  : AppStrings.noFileChosen);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: controller.pickFile,
                child: Container(
                  height: 45,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey400),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.grey200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(AppStrings.chooseFile,
                            style: f14RegularPrimary),
                      ),
                      horizontalSpace10,
                      Expanded(
                        child: Text(
                          fileName,
                          style: f12RegularGrey,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpace5,
              const Text(AppStrings.categoryUploadGuidelines,
                  style: f12SemiboldBlack54),
              verticalSpace8,

              /// 🔹 Image preview
              if (controller.selectedFile.value != null ||
                  controller.existingImageUrl.value.isNotEmpty)
                SizedBox(
                  height: 80,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: controller.selectedFile.value != null
                        ? Image.memory(
                            controller.selectedFile.value!.bytes!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            controller.existingImageUrl.value,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}
