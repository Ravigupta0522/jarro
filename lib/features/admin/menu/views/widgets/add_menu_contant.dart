import 'dart:io';
import 'package:vfoods/core/common/widgets/import_file_widget.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';

import '../../../../../core/models/response_model/category/category_response.dart';

class AddMenuContent extends GetView<AppMenuController> {
  const AddMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      if (Helpers.isDesktop) const AdminHeaderWidget(),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            topActionButton(),
            verticalSpace20,
            Wrap(
              alignment: Helpers.isDesktop
                  ? WrapAlignment.start
                  : WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 20,
              runSpacing: 20,
              children: [
                selectCategories(),
                verticalSpace10,
                foodName(),
                verticalSpace10,
                // foodPrice(),

                // verticalSpace10,
                foodPreparation(),
                verticalSpace10,
                foodBio(),
                verticalSpace10,
                Obx(() => ListView.builder(
                    itemCount: controller.variants.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (bc, i) => Container(
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: AppColors.enableBorderColor),
                              borderRadius: BorderRadius.circular(8)),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Wrap(
                              alignment: WrapAlignment.start,
                              spacing: 10,
                              children: [
                                AppTextField(
                                  textEditingController: TextEditingController(
                                    text: controller.variants[i].label,
                                  ),
                                  titleText: 'Variant Label',
                                  onTextChanged: (p0) {
                                    controller.variants[i].label = p0;
                                  },
                                  textCapitalization: TextCapitalization.words,
                                  hintText: 'e.g.  Quarter, Half, Full',
                                ),
                                AppTextField(
                                  textEditingController: TextEditingController(
                                    text: controller.variants[i].quantityDesc,
                                  ),
                                  titleText: 'Variant Quantity Description',
                                  hintText: 'e.g. 250ml, 2PC, 250g',
                                  onTextChanged: (p0) {
                                    controller.variants[i].quantityDesc = p0;
                                  },
                                  textCapitalization: TextCapitalization.words,
                                ),
                                AppTextField(
                                  textEditingController: TextEditingController(
                                    text: controller.variants[i].price
                                        ?.toString(),
                                  ),
                                  titleText: 'Variant Price',
                                  hintText: 'e.g. 99.9 , 250.0',
                                  onTextChanged: (p0) {
                                    controller.variants[i].price =
                                        double.tryParse(p0);
                                  },
                                  keyboardType: TextInputType.number,
                                ),
                                if (i == controller.variants.length - 1) ...[
                                  GestureDetector(
                                    onTap: () =>
                                        controller.variants.add(MenuVariants()),
                                    child: const CircleAvatar(
                                      radius: 30,
                                      child: Icon(Icons.add),
                                    ),
                                  ),
                                  if (i > 0)
                                    GestureDetector(
                                      onTap: () =>
                                          controller.variants.removeLast(),
                                      child: const CircleAvatar(
                                        radius: 30,
                                        child: Icon(Icons.remove),
                                      ),
                                    ),
                                ]
                              ],
                            ),
                          ),
                        ))),
                verticalSpace10,
                filePickerWidget(),
                verticalSpace10,
                saveMenu(),
              ],
            )
          ],
        ),
      )
    ]);
  }

  Widget filePickerWidget() {
    return SizedBox(
      height: 170,
      width: Get.height * 5,
      child: Obx(() => Wrap(
            spacing: 10,
            alignment: WrapAlignment.center,
            children: [
              ImportFileWidget(
                  onConfirm: (file) {},
                  onFileSelect: (p0) => controller.selectedImages.add(p0),
                  title: null,
                  height: 150,
                  width: 200,
                  allowedExtensions: const ["jpg", "jpeg", "png"],
                  isActionButtonRequired: false,
                  isFileDetailVisible: false),
              ...controller.selectedImages.map((img) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10, top: 10),
                  child: UnconstrainedBox(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(img.path!),
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                            right: 0,
                            child: InkWell(
                              onTap: () {
                                controller.selectedImages.remove(img);
                              },
                              child: CircleAvatar(
                                  backgroundColor:
                                      AppColors.black.withOpacity(.5),
                                  radius: 15,
                                  child: const Icon(
                                    Icons.close,
                                    color: AppColors.white,
                                  )),
                            )),
                      ],
                    ),
                  ),
                );
              }),
            ],
          )),
    );
  }

  Row topActionButton() {
    return Row(
      children: [
        Text(
          (controller.selectedMenu.value != null &&
                  controller.selectedMenu.value!.id != null)
              ? AppStrings.updateMenu
              : AppStrings.addMenu,
          style: f22SemiboldPrimary,
        ),
        const Spacer(),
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
                            controller.createMenuBulkUpload();
                          }
                        },
                        allowedExtensions: const [
                          "xlsx",
                          "xls",
                        ],
                        isActionButtonRequired: true,
                        isFileDetailVisible: false,
                        title: AppStrings.importMenuExcel,
                      ),
                    ),
                  );
                },
                text: AppStrings.import))
      ],
    );
  }

  PrimaryButton saveMenu() {
    // agar selectedMenu null hai ya id empty hai → Create
    final isUpdate = controller.selectedMenu.value != null &&
        controller.selectedMenu.value!.id != null;

    return PrimaryButton(
      onPressed: () => onSave(),
      text: isUpdate ? AppStrings.update : AppStrings.save,
    );
  }

  AppTextField foodBio() {
    return AppTextField(
      titleText: AppStrings.foodBio,
      textEditingController: controller.descriptionCtrl,
    );
  }

  AppTextField foodPrice() {
    return const AppTextField(
      titleText: AppStrings.foodPrize,
      // textEditingController: controller.priceCtrl,
      keyboardType: TextInputType.number,
    );
  }

  AppTextField foodPreparation() {
    return AppTextField(
      titleText: AppStrings.foodPreparation,
      textEditingController: controller.preparationTimeCtrl,
      keyboardType: TextInputType.number,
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
      isEdit ? controller.updateMenu() : controller.createMenu();
    }
  }

  bool get isEdit => controller.selectedMenu.value != null;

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
