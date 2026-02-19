import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/import_file_widget.dart';
import 'package:vfoods/features/admin/menu/views/widgets/image_picker.dart';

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
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                if (Helpers.isDesktop) const AdminHeaderWidget(),
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(Helpers.isDesktop ? 32 : 20),
                        child: AnimatedShimmer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              topActionButtons(),
                              verticalSpace15,
                              // Form container with max width for better desktop layout
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      Helpers.isDesktop ? 800 : double.infinity,
                                ),
                                child: Container(
                                  padding: EdgeInsets.all(
                                      Helpers.isDesktop ? 32 : 20),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.grey300,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Category Name Field
                                      nameTextfield(),
                                      verticalSpace24,
                                      // Image Picker
                                      customFilePicker(),
                                      verticalSpace30,
                                      // Save/Update Button
                                      SizedBox(
                                        width: Helpers.isDesktop
                                            ? 200
                                            : double.infinity,
                                        height: 45,
                                        child: Obx(
                                          () => PrimaryButton(
                                            onPressed: onSave,
                                            text: isEdit
                                                ? AppStrings.update
                                                : AppStrings.save,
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
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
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

    // When editing, image is optional if there's already an existing image
    // When creating, image is required
    if (!isEdit && controller.selectedImages.isEmpty) {
      Helpers.showSnackBar(AppStrings.selectCategoryImage);
      return false;
    }

    // When editing, only require image if there's no existing image
    if (isEdit &&
        controller.selectedImages.isEmpty &&
        controller.existingImageUrls.isEmpty) {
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
    return CustomImagePicker(
      existingImageUrls: controller.existingImageUrls,
      selectedImages: controller.selectedImages,
      onImagesChanged: (newImages) {
        controller.selectedImages.value = newImages;
      },
      title: AppStrings.categoryImage,
      isSingleSelection: true,
      pickerHeight: 45,
      pickerWidth: double.infinity,
    );
  }
}
