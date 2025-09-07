import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';
import 'package:vfoods/core/helpers/exports.dart';

import 'package:vfoods/features/admin/categories/views/add_categories.dart';

import '../../../../../core/models/response_model/category/category_response.dart';

class CategoryCard extends GetWidget<CategoriesController> {
  final Rx<Category> category;

  CategoryCard({super.key, required Category category})
      : category = category.obs;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.enableBorderColor)),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(() => Text(
                            category.value.name ?? "",
                            style: f16BoldBoldGrey,
                            overflow: TextOverflow.ellipsis,
                          )),
                      Text("${category.value.menuItemCount} items",
                          style: f15RegularBlack),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (category.value.restaurantId != null)
            Column(
              children: [
                InkWell(
                  onTap: () {
                    controller.selectedCategory(category.value);
                    controller.categoryNameController.text =
                        category.value.name!;
                    Get.to(() => const AddCategoriesScreen());
                  },
                  child: const Icon(
                    Icons.edit,
                    color: AppColors.primary,
                  ),
                ),
                verticalSpace10,
                InkWell(
                  onTap: () {
                    Get.dialog(ConfirmationDialog(
                      onConfirm: () =>
                          controller.deleteCategory(category.value),
                      message: AppStrings.deleteConfirmMessage,
                    ));
                  },
                  child: const Icon(
                    Icons.delete,
                    color: AppColors.red,
                  ),
                ),
              ],
            )
        ],
      ),
    );
  }

  CircleAvatar iconWidget() {
    return const CircleAvatar(
      backgroundColor: AppColors.primary,
      radius: 20,
      child: Icon(
        Icons.food_bank_outlined,
        color: AppColors.white,
      ),
    );
  }
}
