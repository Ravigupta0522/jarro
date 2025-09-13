// ignore_for_file: deprecated_member_use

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

            // Responsive layout
            LayoutBuilder(
              builder: (context, constraints) {
                bool isMobile = constraints.maxWidth < 600;

                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    SizedBox(
                      width: isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 40) / 2,
                      child: foodName(),
                    ),
                    SizedBox(
                      width: isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 40) / 2,
                      child: selectCategories(),
                    ),
                    SizedBox(
                      width: isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 40) / 2,
                      child: foodPreparation(),
                    ),
                    SizedBox(
                      width: isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 40) / 2,
                      child: foodBio(),
                    ),
                  ],
                );
              },
            ),

            verticalSpace20,
            varient(),
            verticalSpace20,
            // filePickerWidget(),
            customFilePicker(),
            verticalSpace20,
            saveMenu(),
          ],
        ),
      )
    ]);
  }

  Obx varient() {
    return Obx(() => ListView.builder(
          itemCount: controller.variants.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (bc, i) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TextFields Row
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        textEditingController: TextEditingController(
                          text: controller.variants[i].label,
                        ),
                        titleText: 'Label',
                        hintText: 'Quarter, Half, Full',
                        onTextChanged: (p0) =>
                            controller.variants[i].label = p0,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        textEditingController: TextEditingController(
                          text: controller.variants[i].quantityDesc,
                        ),
                        titleText: 'Qty',
                        hintText: '250ml, 2PC, 250g',
                        onTextChanged: (p0) =>
                            controller.variants[i].quantityDesc = p0,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        textEditingController: TextEditingController(
                          text: controller.variants[i].price?.toString(),
                        ),
                        titleText: 'Price',
                        hintText: '99.9 , 250.0',
                        keyboardType: TextInputType.number,
                        onTextChanged: (p0) =>
                            controller.variants[i].price = double.tryParse(p0),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (i == controller.variants.length - 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () =>
                            controller.variants.add(MenuVariants()),
                        icon: const Icon(Icons.add, size: 18),
                        style: ButtonStyle(
                          minimumSize: MaterialStateProperty.all(
                              const Size(25, 25)), // chhota
                          backgroundColor:
                              MaterialStateProperty.all(Colors.green),
                          foregroundColor:
                              MaterialStateProperty.all(Colors.white),
                          shape: MaterialStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  4), // thoda curve, gol nahi
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (i > 0)
                        IconButton(
                          onPressed: () => controller.variants.removeAt(i),
                          icon: const Icon(Icons.remove, size: 18),
                          style: ButtonStyle(
                            minimumSize:
                                MaterialStateProperty.all(const Size(32, 32)),
                            backgroundColor:
                                MaterialStateProperty.all(Colors.red),
                            foregroundColor:
                                MaterialStateProperty.all(Colors.white),
                            shape: MaterialStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
              ],
            ),
          ),
        ));
  }

  // Widget filePickerWidget() {
  //   return SizedBox(
  //     height: 170,
  //     width: Get.height * 5,
  //     child: Obx(() => Wrap(
  //           spacing: 10,
  //           alignment: WrapAlignment.center,
  //           children: [
  //             ImportFileWidget(
  //                 onConfirm: (file) {},
  //  onFileSelect: (p0) => controller.selectedImages.add(p0),
  //                 title: null,
  //                 height: 150,
  //                 width: 200,
  //                 allowedExtensions: const ["jpg", "jpeg", "png"],
  //                 isActionButtonRequired: false,
  //                 isFileDetailVisible: false),
  //             ...controller.selectedImages.map((img) {
  //               return Padding(
  //                 padding: const EdgeInsets.only(right: 10, top: 10),
  //                 child: UnconstrainedBox(
  //                   child: Stack(
  //                     children: [
  //                       ClipRRect(
  //                         borderRadius: BorderRadius.circular(8),
  //                         child: Image.file(
  //                           File(img.path!),
  //                           width: 150,
  //                           height: 150,
  //                           fit: BoxFit.cover,
  //                         ),
  //                       ),
  //                       Positioned(
  //                           right: 0,
  //                           child: InkWell(
  //                             onTap: () {
  //                               controller.selectedImages.remove(img);
  //                             },
  //                             child: CircleAvatar(
  //                                 backgroundColor:
  //                                     AppColors.black.withOpacity(.5),
  //                                 radius: 15,
  //                                 child: const Icon(
  //                                   Icons.close,
  //                                   color: AppColors.white,
  //                                 )),
  //                           )),
  //                     ],
  //                   ),
  //                 ),
  //               );
  //             }),
  //           ],
  //         )),
  //   );
  // }
  Widget customFilePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Food Image",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Obx(() {
          // पहले से saved images में से last file का नाम दिखाओ
          final fileName = controller.selectedImages.isNotEmpty
              ? controller.selectedImages.last.name
              : "No file chosen";

          return InkWell(
            onTap: () async {
              // नए files pick करने पर selectedImages में add करो
              final picked = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ["jpg", "jpeg", "png"],
                allowMultiple: true,
              );
              if (picked != null && picked.files.isNotEmpty) {
                controller.selectedImages.addAll(picked.files);
              }
            },
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "Choose file",
                      style: TextStyle(color: Colors.black87),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      fileName,
                      style: const TextStyle(color: Colors.black54),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        const Text(
          "You can upload any image size",
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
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
