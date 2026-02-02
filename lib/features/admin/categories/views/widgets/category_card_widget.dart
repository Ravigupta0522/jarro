import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/categories/views/widgets/add_category_widget.dart';
import '../../../../../core/models/response_model/category/category_response.dart';

class CategoryCardWidget extends GetWidget<CategoriesController> {
  final Category category;
  final double? width;

  const CategoryCardWidget({
    super.key,
    required this.category,
    this.width = 280,
  });

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -4.0, 0.0))
              : Matrix4.identity(),
          width: width,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered ? AppColors.primary : AppColors.grey300,
              width: isHovered ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? AppColors.primary.withOpacity(0.15)
                    : Colors.black.withOpacity(0.06),
                blurRadius: isHovered ? 16 : 8,
                offset: isHovered ? const Offset(0, 6) : const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              buildCategoryImage(category.imageUrl),
              horizontalSpace16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category.name ?? "",
                      style: f16BoldGrey.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    verticalSpace4,
                    Text(
                      "${category.menuItemCount ?? 0} ${AppStrings.items.toLowerCase()}",
                      style: f14RegularGrey.copyWith(
                        fontSize: 13,
                        color: AppColors.grey600,
                      ),
                    ),
                    verticalSpace8,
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
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            fullUrl,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => buildFallbackIcon(),
          ),
        ),
      );
    } else {
      return buildFallbackIcon();
    }
  }

  /// ✅ Fallback Icon
  Widget buildFallbackIcon() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.category_outlined,
        color: AppColors.white,
        size: 32,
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
          isActive ? AppStrings.active : AppStrings.inactive.capitalize!,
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
