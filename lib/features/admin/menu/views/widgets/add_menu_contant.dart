// ignore_for_file: deprecated_member_use

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import '../../../../../core/common/widgets/import_file_widget.dart';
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              topActionButton(),
              verticalSpace20,
              buildFormFields(context),
              verticalSpace20,
              const MenuVariantsWidget(), // variants section
              verticalSpace20,
              customFilePicker(),
              verticalSpace20,
              saveMenuButton(),
            ],
          ),
        ),
      ],
    );
  }

  /// Form fields wrapped in a method
  Widget buildFormFields(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;
        double fieldWidth =
            isMobile ? constraints.maxWidth : (constraints.maxWidth - 40) / 2;

        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            SizedBox(width: fieldWidth, child: foodName()),
            SizedBox(width: fieldWidth, child: selectCategories()),
            SizedBox(width: fieldWidth, child: foodPreparation()),
            SizedBox(width: fieldWidth, child: foodBio()),
          ],
        );
      },
    );
  }

  /// Top action with title + bulk import button
  Row topActionButton() {
    return Row(
      children: [
        Text(
          isEdit ? AppStrings.updateMenu : AppStrings.addMenu,
          style: f22SemiboldPrimary,
        ),
        const Spacer(),
        SizedBox(
          width: 100,
          height: 30,
          child: PrimaryButton(
            onPressed: importMenuExcel,
            text: AppStrings.import,
          ),
        ),
      ],
    );
  }

  /// Open import dialog
  void importMenuExcel() {
    Get.dialog(
      Dialog(
        child: ImportFileWidget(
          height: 300,
          width: 300,
          onConfirm: (file) {
            if (file != null) {
              controller.selectedFiles.add(file);
              controller.createMenuBulkUpload();
            }
          },
          allowedExtensions: const ["xlsx", "xls"],
          isActionButtonRequired: true,
          isFileDetailVisible: false,
          title: AppStrings.importMenuExcel,
        ),
      ),
    );
  }

  /// Save / Update button
  PrimaryButton saveMenuButton() {
    return PrimaryButton(
      onPressed: onSave,
      text: isEdit ? AppStrings.update : AppStrings.save,
    );
  }

  /// File picker
  Widget customFilePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.foodImage, style: f14RegularGrey),
        verticalSpace8,
        Obx(() {
          final fileName = controller.selectedImages.isNotEmpty
              ? controller.selectedImages.last.name
              : AppStrings.noFileChosen;

          return InkWell(
            onTap: pickFoodImages,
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.grey200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(AppStrings.chooseFile,
                        style: f14RegularPrimary),
                  ),
                  horizontalSpace10,
                  Expanded(
                    child: Text(fileName,
                        style: f12RegularGrey, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          );
        }),
        verticalSpace5,
        const Text(AppStrings.uploadGuidelines, style: f12SemiboldBlack54),
      ],
    );
  }

  /// Pick images method
  void pickFoodImages() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png"],
      allowMultiple: true,
    );
    if (picked != null && picked.files.isNotEmpty) {
      controller.selectedImages.addAll(picked.files);
    }
  }

  /// Text fields
  AppTextField foodName() => AppTextField(
      titleText: AppStrings.menuItemName,
      textEditingController: controller.menuNameCtrl);

  AppTextField foodPreparation() => AppTextField(
      titleText: AppStrings.foodPreparation,
      textEditingController: controller.preparationTimeCtrl,
      keyboardType: TextInputType.number);

  AppTextField foodBio() => AppTextField(
      titleText: AppStrings.foodBio,
      textEditingController: controller.descriptionCtrl);

  Widget selectCategories() => Obx(() => AppDropdown(
        titleText: AppStrings.selectCategories,
        items: controller.categories,
        itemAsString: (cat) => cat.name ?? '',
        selectedItem: controller.selectedCategory.value,
        onChanged: (newCat) => controller.selectedCategory.value = newCat,
        hintText: AppStrings.chooseCategories,
      ));

  /// Save / Update handler
  void onSave() {
    if (!validateMenuForm()) return;
    isEdit ? controller.updateMenu() : controller.createMenu();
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

  bool get isEdit => controller.selectedMenu.value != null;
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
