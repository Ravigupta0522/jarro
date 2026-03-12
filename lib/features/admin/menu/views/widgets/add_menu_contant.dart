// ignore_for_file: deprecated_member_use

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'image_picker.dart';
import '../../../../../core/models/response_model/category/category_response.dart';
import '../../../../../core/models/response_model/menu/common_menu_res.dart';

class AddMenuContent extends GetView<AppMenuController> {
  const AddMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return ListView(
              padding: const EdgeInsets.only(bottom: 20),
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
          },
        ),
      ),
    );
  }

  /// Top action with title + bulk import button
  Widget _topActionButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Obx(() => Text(
              controller.isEditMode.value
                  ? AppStrings.updateMenu.tr
                  : AppStrings.addMenu.tr,
              style: f22SemiboldPrimary,
            )),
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
                  titleText: AppStrings.menuItemName.tr,
                  textEditingController: controller.menuNameCtrl),
            ),
            SizedBox(
              width: fieldWidth,
              child: Obx(() => AppDropdown<Category>(
                    titleText: AppStrings.selectCategories.tr,
                    items: controller.categories,
                    itemAsString: (cat) => cat.name ?? '',
                    selectedItem: controller.selectedCategory.value?.id == null
                        ? null
                        : controller.selectedCategory.value,
                    onChanged: (newCat) =>
                        controller.selectedCategory.value = newCat,
                    hintText: AppStrings.chooseCategories.tr,
                  )),
            ),
            SizedBox(
              width: fieldWidth,
              child: AppTextField(
                  titleText: AppStrings.foodPreparation.tr,
                  textEditingController: controller.preparationTimeCtrl,
                  keyboardType: TextInputType.number),
            ),
            SizedBox(
              width: fieldWidth,
              child: AppTextField(
                  titleText: AppStrings.foodBio.tr,
                  textEditingController: controller.descriptionCtrl),
            ),
          ],
        );
      },
    );
  }

  /// Save / Update button
  Widget _saveMenuButton() {
    return Obx(() => PrimaryButton(
          onPressed: _onSave,
          text:
              controller.isEditMode.value ? AppStrings.update.tr : AppStrings.save.tr,
        ));
  }

  Widget _buildImagePicker() {
    return CustomImagePicker(
      pickerHeight: 45,
      title: AppStrings.foodImage.tr,
      existingImageUrls: controller.existingImageUrls,
      selectedImages: controller.selectedImages,
      onImagesChanged: (newImages) {
        controller.selectedImages.assignAll(newImages);
      },
    );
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
      Helpers.showSnackBar(AppStrings.enterMenuName.tr);
      return false;
    }
    if (controller.descriptionCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterDescription.tr);
      return false;
    }
    if (controller.preparationTimeCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterMenuPreparationTime.tr);
      return false;
    }
    if (controller.selectedCategory.value == null) {
      Helpers.showSnackBar(AppStrings.enterCategories.tr);
      return false;
    }
    return true;
  }
}

class MenuVariantsWidget extends StatefulWidget {
  const MenuVariantsWidget({super.key});

  @override
  State<MenuVariantsWidget> createState() => _MenuVariantsWidgetState();
}

class _MenuVariantsWidgetState extends State<MenuVariantsWidget> {
  final AppMenuController controller = Get.find<AppMenuController>();

  // Stable controllers — one set per variant row
  List<TextEditingController> labelCtrls = [];
  List<TextEditingController> qtyCtrls = [];
  List<TextEditingController> priceCtrls = [];

  @override
  void initState() {
    super.initState();
    _syncControllers();
    // Re-sync whenever variants list changes (add/remove/reset)
    ever(controller.variants, (_) {
      if (mounted) {
        setState(() => _syncControllers());
      }
    });
  }

  /// Syncs the controller lists to match current variants length.
  /// Reuses existing controllers where possible so focus is not lost.
  void _syncControllers() {
    final variants = controller.variants;
    final newLen = variants.length;
    final oldLen = labelCtrls.length;

    if (newLen > oldLen) {
      // Add controllers for the new variants
      for (int i = oldLen; i < newLen; i++) {
        labelCtrls.add(TextEditingController(text: variants[i].label));
        qtyCtrls.add(TextEditingController(text: variants[i].quantityDesc));
        priceCtrls
            .add(TextEditingController(text: variants[i].price?.toString()));
      }
    } else if (newLen < oldLen) {
      // Dispose and remove extra controllers
      for (int i = newLen; i < oldLen; i++) {
        labelCtrls[i].dispose();
        qtyCtrls[i].dispose();
        priceCtrls[i].dispose();
      }
      labelCtrls = labelCtrls.sublist(0, newLen);
      qtyCtrls = qtyCtrls.sublist(0, newLen);
      priceCtrls = priceCtrls.sublist(0, newLen);
    } else {
      // Same length but might be a full reset — update text if it differs
      for (int i = 0; i < newLen; i++) {
        final lText = variants[i].label ?? '';
        final qText = variants[i].quantityDesc ?? '';
        final pText = variants[i].price?.toString() ?? '';
        if (labelCtrls[i].text != lText) labelCtrls[i].text = lText;
        if (qtyCtrls[i].text != qText) qtyCtrls[i].text = qText;
        if (priceCtrls[i].text != pText) priceCtrls[i].text = pText;
      }
    }
  }

  @override
  void dispose() {
    for (final c in labelCtrls) {
      c.dispose();
    }
    for (final c in qtyCtrls) {
      c.dispose();
    }
    for (final c in priceCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final variants = controller.variants;
      return ListView.builder(
        itemCount: variants.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, i) {
          if (i >= labelCtrls.length) return const SizedBox.shrink();
          final variant = variants[i];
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
                        textEditingController: labelCtrls[i],
                        titleText: AppStrings.label.tr,
                        hintText: AppStrings.labelHint.tr,
                        onTextChanged: (value) => variant.label = value,
                      ),
                    ),
                    horizontalSpace10,
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        textEditingController: qtyCtrls[i],
                        titleText: AppStrings.qty.tr,
                        hintText: AppStrings.qtyHint.tr,
                        onTextChanged: (value) => variant.quantityDesc = value,
                      ),
                    ),
                    horizontalSpace10,
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        textEditingController: priceCtrls[i],
                        titleText: AppStrings.price.tr,
                        hintText: AppStrings.priceHint.tr,
                        keyboardType: TextInputType.number,
                        onTextChanged: (value) =>
                            variant.price = double.tryParse(value),
                      ),
                    ),
                  ],
                ),
                verticalSpace10,
                if (i == variants.length - 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () {
                          controller.variants.add(MenuVariants());
                        },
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
                  ),
              ],
            ),
          );
        },
      );
    });
  }
}
