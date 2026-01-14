import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/categories/views/widgets/add_category_widget.dart';
import '../../../../../core/models/response_model/category/category_response.dart';

class CategoryCardWidget extends GetWidget<CategoriesController> {
  final Category category;
  final double? width;

  const CategoryCardWidget({
    super.key,
    required this.category,
    this.width = 220,
  });

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -5.0, 0.0))
              : Matrix4.identity(),
          width: width,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isHovered
                ? AppColors.primary.withOpacity(0.05)
                : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered
                  ? AppColors.primary
                  : ((category.isActive == true)
                      ? AppColors.enableBorderColor
                      : AppColors.primaryAmazon.withOpacity(0.5)),
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.black12,
                blurRadius: isHovered ? 12 : 4,
                offset: isHovered ? const Offset(0, 8) : const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              buildCategoryImage(category.imageUrl),
              horizontalSpace12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category.name ?? "",
                      style: f16BoldGrey,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "${category.menuItemCount ?? 0} items",
                      style: f14RegularGrey,
                    ),
                    verticalSpace5,
                    buildStatusIndicator(category.isActive ?? false),
                  ],
                ),
              ),
              // ✅ Edit / Delete
              if (category.restaurantId != null)
                buildEditDeleteActions(category),
            ],
          ),
        );
      },
    );
  }

  /// ✅ Category Image with fallback
  Widget buildCategoryImage(String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      final fullUrl = imageUrl;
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

  /// ✅ Fallback Icon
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

  /// ✅ Status Indicator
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

  /// ✅ Edit / Delete Actions
  Widget buildEditDeleteActions(Category category) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HoverWidget(
          onTap: () {
            controller.onEditCategoryTap(category);
            controller.categoryNameController.text = category.name ?? "";
            Get.to(() => const AddCategoriesScreen());
          },
          builder: (isHovered) => Icon(
            Icons.edit,
            color: isHovered
                ? AppColors.primary.withOpacity(0.7)
                : AppColors.primary,
            size: isHovered ? 26 : 24,
          ),
        ),
        verticalSpace10,
        HoverWidget(
          onTap: () {
            Get.dialog(
              ConfirmationDialog(
                onConfirm: () {
                  Get.back();
                  controller.deleteCategory(category);
                },
                message: AppStrings.deleteConfirmMessage,
              ),
            );
          },
          builder: (isHovered) => Icon(
            Icons.delete,
            color: isHovered ? AppColors.red.withOpacity(0.7) : AppColors.red,
            size: isHovered ? 26 : 24,
          ),
        ),
      ],
    );
  }
}
