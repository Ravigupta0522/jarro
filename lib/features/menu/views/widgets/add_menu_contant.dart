import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/menu/menu_controller.dart';
import '../../../../core/common/widgets/dropdown.dart';
import '../../../../core/models/response_model/category/category_response.dart';

class AddMenuContent extends GetView<AppMenuController> {
  const AddMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.put(CategoriesController());

    return Obx(() => ListView(children: [
          if (Helpers.isDesktop) const TopHeaderWidget(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                topActionButton(),
                verticalSpace20,

                /// ✅ Add Category Dropdown Here
                selectCategories(categoryController),
                verticalSpace10,
                foodName(),
                verticalSpace10,
                foodPrice(),
                verticalSpace10,
                foodBio(),
                verticalSpace10,
                // AppTextField(titleText: AppStrings.foodImg),
                verticalSpace20,
                saveMenu(categoryController),
              ],
            ),
          )
        ]));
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

  PrimaryButton saveMenu(CategoriesController categoryController) {
    return PrimaryButton(
        onPressed: () => onSave(categoryController), text: AppStrings.save);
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

  AppDropdown<Category> selectCategories(
      CategoriesController categoryController) {
    return AppDropdown<Category>(
      titleText: "Select Category",
      items: categoryController.categories, // categories ctrl
      itemAsString: (cat) => cat.name ?? 'Unnamed',
      selectedItem:
          categoryController.selectedCategory.value, // categories select item
      onChanged: (newCat) {
        categoryController.selectedCategory.value = newCat;
      },
      hintText: "Choose a category",
      isShowErrorBorder: false,
      showSuccessBorder: true,
    );
  }

  void onSave(CategoriesController categoryController) {
    if (validateMenuForm(categoryController)) {
      isEdit ? controller.editMenuItem() : controller.createMenu();
    }
  }

  bool get isEdit => controller.selectedMenu.value != null;

  bool validateMenuForm(CategoriesController categoryController) {
    if (controller.menuNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter menu name");
      return false;
    }

    if (controller.descriptionCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter description");
      return false;
    }

    if (controller.priceCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter price");
      return false;
    }

    if (categoryController.selectedCategory.value == null) {
      Helpers.showSnackBar("Please select a category");
      return false;
    }

    return true;
  }
}
