import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/categories/views/add_categories.dart';
import '../../../../core/models/response_model/category/category_response.dart';

class CategoryCard extends GetWidget<CategoriesController> {
  final Rx<Category> category;

  CategoryCard({super.key, required Category category})
      : category = category.obs;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 6,
            spreadRadius: 2,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: AppColors.enableBorderColor.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon avatar
          iconWidget(),
          horizontalSpace10,

          // Category name + count
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                      category.value.name ?? "",
                      style: f16BoldBoldGrey.copyWith(
                        color: AppColors.primary,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    )),
                const SizedBox(height: 4),
                Text(
                  "${category.value.menuItemCount} items",
                  style: f15RegularBlack.copyWith(color: Colors.grey[700]),
                ),
              ],
            ),
          ),

          // Edit / Delete buttons aligned right
          if (category.value.restaurantId != null) ...[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    controller.selectedCategory(category.value);
                    controller.categoryNameController.text =
                        category.value.name!;
                    Get.to(() => const AddCategoriesScreen());
                  },
                  icon: const Icon(Icons.edit,
                      color: AppColors.primary, size: 22),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    Get.dialog(ConfirmationDialog(
                      onConfirm: () =>
                          controller.deleteCategory(category.value),
                      message: AppStrings.deleteConfirmMessage,
                    ));
                  },
                  icon: const Icon(Icons.delete,
                      color: AppColors.primary, size: 22),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget iconWidget() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.category,
        color: AppColors.white,
        size: 20,
      ),
    );
  }
}
