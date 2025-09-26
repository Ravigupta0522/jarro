// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import '../../../../../core/common/widgets/import_file_widget.dart';
import '../../../../../core/models/response_model/category/category_response.dart';
import '../../../../../core/models/response_model/menu/common_menu_res.dart';

class AddMenuContent extends GetView<AppMenuController> {
  const AddMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
        Padding(
          padding: const EdgeInsets.all(20),
          child: AnimatedShimmer(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _topActionButton(),
                verticalSpace20,
                _buildFormFields(context),
                verticalSpace20,
                const MenuVariantsWidget(), // variants section
                verticalSpace20,
                _buildImagePicker(),
                verticalSpace20,
                _saveMenuButton(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Top action with title + bulk import button
  Widget _topActionButton() {
    return Row(
      children: [
        Obx(() => Text(
              controller.isEditMode.value
                  ? AppStrings.updateMenu
                  : AppStrings.addMenu,
              style: f22SemiboldPrimary,
            )),
        const Spacer(),
        SizedBox(
          width: 100,
          height: 30,
          child: PrimaryButton(
            onPressed: _importMenuExcel,
            text: AppStrings.import,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;
        double fieldWidth =
            isMobile ? constraints.maxWidth : (constraints.maxWidth - 20) / 2;

        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            SizedBox(
              width: fieldWidth,
              child: AppTextField(
                  titleText: AppStrings.menuItemName,
                  textEditingController: controller.menuNameCtrl),
            ),
            SizedBox(
              width: fieldWidth,
              child: Obx(() => AppDropdown<Category>(
                    titleText: AppStrings.selectCategories,
                    items: controller.categories,
                    itemAsString: (cat) => cat.name ?? '',
                    selectedItem: controller.selectedCategory.value?.id == null
                        ? null
                        : controller.selectedCategory.value,
                    onChanged: (newCat) =>
                        controller.selectedCategory.value = newCat,
                    hintText: AppStrings.chooseCategories,
                  )),
            ),
            SizedBox(
              width: fieldWidth,
              child: AppTextField(
                  titleText: AppStrings.foodPreparation,
                  textEditingController: controller.preparationTimeCtrl,
                  keyboardType: TextInputType.number),
            ),
            SizedBox(
              width: fieldWidth,
              child: AppTextField(
                  titleText: AppStrings.foodBio,
                  textEditingController: controller.descriptionCtrl),
            ),
          ],
        );
      },
    );
  }

  /// Open import dialog
  void _importMenuExcel() {
    Get.dialog(
      AnimatedShimmer(
        child: Dialog(
          child: ImportFileWidget(
            height: 300,
            width: 300,
            onConfirm: (file) {
              if (file != null) {
                controller.selectedFiles.add(file);
              }
            },
            allowedExtensions: const ["xlsx", "xls"],
            isActionButtonRequired: true,
            isFileDetailVisible: false,
            title: AppStrings.importMenuExcel,
          ),
        ),
      ),
    );
  }

  /// Save / Update button
  Widget _saveMenuButton() {
    return Obx(() => PrimaryButton(
          onPressed: _onSave,
          text:
              controller.isEditMode.value ? AppStrings.update : AppStrings.save,
        ));
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.foodImage, style: f14RegularGrey),
        verticalSpace8,
        Obx(() {
          final totalImages = [
            ...controller.existingImageUrls,
            ...controller.selectedImages
          ];
          final hasImages = totalImages.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: _pickFoodImages,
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
                          hasImages
                              ? "${totalImages.length} file(s) selected"
                              : AppStrings.noFileChosen,
                          style: f12RegularGrey,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpace8,
              if (hasImages)
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: totalImages.length,
                    separatorBuilder: (_, __) => horizontalSpace8,
                    itemBuilder: (context, index) {
                      Widget imageWidget;

                      if (index < controller.existingImageUrls.length) {
                        // Existing images (from server)
                        final url = controller.existingImageUrls[index];
                        imageWidget = Image.network(
                          url,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 100,
                            height: 100,
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image),
                          ),
                        );
                      } else {
                        // Newly picked images
                        final file = controller.selectedImages[
                            index - controller.existingImageUrls.length];
                        if (kIsWeb && file.bytes != null) {
                          imageWidget = Image.memory(
                            file.bytes!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          );
                        } else if (file.path!.startsWith('http')) {
                          imageWidget = Image.network(
                            file.path!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          );
                        } else {
                          imageWidget = Image.file(
                            File(file.path!),
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          );
                        }
                      }

                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageWidget,
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () {
                                if (index <
                                    controller.existingImageUrls.length) {
                                  controller.existingImageUrls.removeAt(index);
                                } else {
                                  controller.selectedImages.removeAt(index -
                                      controller.existingImageUrls.length);
                                }
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          );
        }),
        verticalSpace5,
        const Text(AppStrings.uploadGuidelines, style: f12SemiboldBlack54),
      ],
    );
  }

  /// Pick images method
  void _pickFoodImages() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png"],
      allowMultiple: true,
    );
    if (picked != null && picked.files.isNotEmpty) {
      controller.selectedImages.addAll(picked.files);
    }
  }

  /// Save / Update handler
  void _onSave() {
    if (!validateMenuForm()) return;
    controller.isEditMode.value
        ? controller.updateMenu()
        : controller.createMenu();
  }

  /// Validation
  bool validateMenuForm() {
    if (controller.menuNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterMenuName);
      return false;
    }
    if (controller.descriptionCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterDescription);
      return false;
    }
    if (controller.preparationTimeCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterMenuPreparationTime);
      return false;
    }
    if (controller.selectedCategory.value == null) {
      Helpers.showSnackBar(AppStrings.enterCategories);
      return false;
    }
    return true;
  }
}

class MenuVariantsWidget extends GetView<AppMenuController> {
  const MenuVariantsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => ListView.builder(
          itemCount: controller.variants.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, i) {
            final variant = controller.variants[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          textEditingController:
                              TextEditingController(text: variant.label),
                          titleText: 'Label',
                          hintText: 'Quarter, Half, Full',
                          onTextChanged: (value) => variant.label = value,
                        ),
                      ),
                      horizontalSpace10,
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          textEditingController:
                              TextEditingController(text: variant.quantityDesc),
                          titleText: 'Qty',
                          hintText: '250ml, 2PC, 250g',
                          onTextChanged: (value) =>
                              variant.quantityDesc = value,
                        ),
                      ),
                      horizontalSpace10,
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          textEditingController: TextEditingController(
                              text: variant.price?.toString()),
                          titleText: 'Price',
                          hintText: '99.9 , 250.0',
                          keyboardType: TextInputType.number,
                          onTextChanged: (value) =>
                              variant.price = double.tryParse(value),
                        ),
                      ),
                    ],
                  ),
                  verticalSpace10,
                  if (i == controller.variants.length - 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () =>
                              controller.variants.add(MenuVariants()),
                          icon: const Icon(Icons.add, size: 18),
                          style: ButtonStyle(
                            minimumSize:
                                MaterialStateProperty.all(const Size(25, 25)),
                            backgroundColor:
                                MaterialStateProperty.all(AppColors.green),
                            foregroundColor:
                                MaterialStateProperty.all(AppColors.white),
                            shape: MaterialStateProperty.all(
                              RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                        ),
                        horizontalSpace8,
                        if (i > 0)
                          IconButton(
                            onPressed: () => controller.variants.removeAt(i),
                            icon: const Icon(Icons.remove, size: 18),
                            style: ButtonStyle(
                              minimumSize:
                                  MaterialStateProperty.all(const Size(32, 32)),
                              backgroundColor:
                                  MaterialStateProperty.all(AppColors.red),
                              foregroundColor:
                                  MaterialStateProperty.all(AppColors.white),
                              shape: MaterialStateProperty.all(
                                RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4)),
                              ),
                            ),
                          ),
                      ],
                    )
                ],
              ),
            );
          },
        ));
  }
}
