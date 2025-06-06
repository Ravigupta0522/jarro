import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/menu/menu_controller.dart';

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
            Row(
              children: [
                const Text(
                  AppStrings.addMenu,
                  style: f22SemiboldPrimary,
                ),
                const Spacer(),
                SizedBox(
                    width: 100,
                    height: 30,
                    child: PrimaryButton(
                        onPressed: () {}, text: AppStrings.import))
              ],
            ),
            verticalSpace20,
            AppTextField(
              titleText: AppStrings.menuItemName,
              textEditingController: controller.menuNameCtrl,
            ),
            verticalSpace10,
            AppTextField(
              titleText: AppStrings.foodPrize,
              textEditingController: controller.priceCtrl,
            ),
            verticalSpace10,
            AppTextField(
              titleText: AppStrings.foodBio,
              textEditingController: controller.descriptionCtrl,
            ),
            verticalSpace10,
            AppTextField(
              titleText: AppStrings.foodImg,
              //textEditingController: controller.imageUrlCtrl,
            ),
            verticalSpace10,
            PrimaryButton(
                onPressed: () {
                  onSave();
                  //controller.createMenu();
                },
                text: AppStrings.save)
          ],
        ),
      )
    ]);
  }

  void onSave() {
    if (validateMenuForm()) {
      isEdit ? controller.editMenuItem() : controller.createMenu();
      // controller.createTable();
    }
  }

  bool get isEdit => controller.selectedMenu.value != null;

  bool validateMenuForm() {
    if (controller.menuNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter table number");
      return false;
    }

    if (controller.descriptionCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter table number");
      return false;
    }

    if (controller.priceCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter table number");
      return false;
    }
    return true;
  }
}
