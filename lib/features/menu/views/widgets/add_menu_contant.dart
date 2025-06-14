import 'dart:io';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/menu/menu_controller.dart';

import '../../../../core/models/response_model/category/category_response.dart';

class AddMenuContent extends GetView<AppMenuController> {
  const AddMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      if (Helpers.isDesktop) const TopHeaderWidget(),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            topActionButton(),
            verticalSpace20,
            selectCategories(),
            verticalSpace10,
            foodName(),
            verticalSpace10,
            foodPrice(),
            verticalSpace10,
            foodBio(),
            verticalSpace10,
            filePickerWidget(),
            verticalSpace20,
            saveMenu(),
          ],
        ),
      )
    ]);
  }

  Widget filePickerWidget() {
    return Obx(() {
      final filePath = controller.selectedFilePath.value;
      final file = File(filePath);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Upload Food Image', style: f16BoldBoldGrey),
          const SizedBox(height: 10),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: controller.pickFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Choose Image'),
              ),
              const SizedBox(width: 20),
              if (filePath.isNotEmpty && file.existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    file,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }

  Row topActionButton() {
    return Row(
      children: [
        const Text(AppStrings.addMenu, style: f22SemiboldPrimary),
        const Spacer(),
        SizedBox(
            width: 100,
            height: 30,
            child: PrimaryButton(onPressed: () {}, text: AppStrings.import))
      ],
    );
  }

  PrimaryButton saveMenu() {
    return PrimaryButton(onPressed: () => onSave(), text: AppStrings.save);
  }

  AppTextField foodBio() {
    return AppTextField(
      titleText: AppStrings.foodBio,
      textEditingController: controller.descriptionCtrl,
    );
  }

  AppTextField foodPrice() {
    return AppTextField(
      titleText: AppStrings.foodPrize,
      textEditingController: controller.priceCtrl,
    );
  }

  AppTextField foodName() {
    return AppTextField(
      titleText: AppStrings.menuItemName,
      textEditingController: controller.menuNameCtrl,
    );
  }

  Widget selectCategories() {
    return Obx(() => AppDropdown<Category>(
        titleText: AppStrings.selectCategories,
        items: controller.categories,
        itemAsString: (cat) => cat.name ?? '',
        selectedItem: controller.selectedCategory.value,
        onChanged: (newCat) {
          controller.selectedCategory.value = newCat;
        },
        hintText: AppStrings.chooseCategories));
  }

  void onSave() {
    if (validateMenuForm()) {
      isEdit ? controller.editMenuItem() : controller.createMenu();
    }
  }

  bool get isEdit => controller.selectedMenu.value != null;

  bool validateMenuForm() {
    if (controller.menuNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.entermenuName);
      return false;
    }

    if (controller.descriptionCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterdescription);
      return false;
    }

    if (controller.priceCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.entermenuPrice);
      return false;
    }

    if (controller.selectedCategory.value == null) {
      Helpers.showSnackBar(AppStrings.enterCategories);
      return false;
    }

    return true;
  }
}
