import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';
import 'package:vfoods/features/admin/categories/views/add_categories.dart';
import '../../../../../core/models/response_model/category/category_response.dart';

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
        border: Border.all(
          color: category.value.isActive == true
              ? AppColors.enableBorderColor
              : AppColors.primaryAmazon.withOpacity(0.5),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 🔹 Category Image
          buildCategoryImage(category.value.imageUrl),

          horizontalSpace12,

          // 🔹 Name, Items & Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Obx(() => Text(
                      category.value.name ?? "",
                      style: f16BoldGrey,
                      overflow: TextOverflow.ellipsis,
                    )),
                Text(
                  "${category.value.menuItemCount ?? 0} items",
                  style: f14RegularGrey,
                ),
                verticalSpace5,
                buildStatusIndicator(category.value.isActive ?? false),
              ],
            ),
          ),

          // 🔹 Edit / Delete Actions
          if (category.value.restaurantId != null)
            buildEditDeleteActions(category.value),
        ],
      ),
    );
  }

  // ---------------- Common Methods ----------------

  /// 🔹 Category Image with fallback
  Widget buildCategoryImage(String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      final fullUrl = "https://dev-api.jarro.in/$imageUrl";
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.network(
          fullUrl,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => buildFallbackIcon(),
        ),
      );
    } else {
      return buildFallbackIcon();
    }
  }

  /// 🔹 Fallback Icon
  CircleAvatar buildFallbackIcon() {
    return const CircleAvatar(
      backgroundColor: AppColors.green,
      radius: 24,
      child: Icon(
        Icons.category_outlined,
        color: AppColors.white,
        size: 30,
      ),
    );
  }

  /// 🔹 Status Indicator
  Widget buildStatusIndicator(bool isActive) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.red,
            shape: BoxShape.circle,
          ),
        ),
        horizontalSpace5,
        Text(
          isActive ? "Active" : "Inactive",
          style: f12RegularGrey,
        ),
      ],
    );
  }

  /// 🔹 Edit / Delete Actions
  Widget buildEditDeleteActions(Category category) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: () {
            controller.onEditCategoryTap(category);
            controller.categoryNameController.text = category.name ?? "";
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
            Get.dialog(
              ConfirmationDialog(
                onConfirm: () => controller.deleteCategory(category),
                message: AppStrings.deleteConfirmMessage,
              ),
            );
          },
          child: const Icon(
            Icons.delete,
            color: AppColors.red,
          ),
        ),
      ],
    );
  }
}
