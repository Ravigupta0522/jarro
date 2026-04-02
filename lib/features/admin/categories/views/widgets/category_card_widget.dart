import 'package:vfoods/core/helpers/exports.dart';
import '../../../../../core/models/response_model/category/category_response.dart';
import 'package:vfoods/features/admin/categories/views/widgets/add_category_widget.dart';

class CategoryCardWidget extends GetWidget<CategoriesController> {
  final Category category;
  final double? width;
  final double? height;

  const CategoryCardWidget({
    super.key,
    required this.category,
    this.width = 150,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -4.0))
              : Matrix4.identity(),
          width: width,
          height: height,
          padding: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHovered ? AppColors.primary : AppColors.grey300,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: isHovered ? 14 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              /// ================= IMAGE (Full Width) =================
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: SizedBox(
                  height: 70,
                  width: double.infinity,
                  child:
                      category.imageUrl != null && category.imageUrl!.isNotEmpty
                          ? Image.network(
                              category.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => buildFallbackIcon(),
                            )
                          : buildFallbackIcon(),
                ),
              ),

              /// ================= CONTENT =================
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5.0, vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Title
                      categoryName(),
                      verticalSpace3,

                      /// Status
                      buildStatusIndicator(category.isActive ?? false),
                      verticalSpace10,

                      /// Actions
                      actionButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Text categoryName() {
    return Text(
      category.name?.capitalizeFirstLetter() ?? "",
      textAlign: TextAlign.left,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: f14BoldBlack.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    );
  }

  Row actionButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        /// ✏ Edit
        HoverWidget(
          onTap: () {
            controller.onEditCategoryTap(category);
            controller.categoryNameController.text = category.name ?? "";
            Get.to(() => const AddCategoriesScreen());
          },
          builder: (hover) => Icon(
            Icons.edit,
            size: hover ? 20 : 18,
            color:
                hover ? AppColors.primary.withOpacity(0.8) : AppColors.primary,
          ),
        ),
        horizontalSpace20,

        /// 🗑 Delete
        HoverWidget(
          onTap: () {
            Get.dialog(
              ConfirmationDialog(
                message: AppStrings.deleteConfirmMessage.tr,
                onConfirm: () {
                  controller.deleteCategory(category);
                },
              ),
            );
          },
          builder: (hover) => Icon(
            Icons.delete,
            size: hover ? 20 : 18,
            color: hover ? AppColors.red.withOpacity(0.8) : AppColors.red,
          ),
        ),
      ],
    );
  }

  /// 🔥 Fallback Icon
  Widget buildFallbackIcon() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.9),
            AppColors.primary.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.restaurant_menu,
          color: AppColors.white,
          size: 32,
        ),
      ),
    );
  }

  /// 🔥 Status Indicator
  Widget buildStatusIndicator(bool isActive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.red,
            shape: BoxShape.circle,
          ),
        ),
        horizontalSpace4,
        Text(
          isActive ? AppStrings.active.tr : AppStrings.inactive.tr.capitalize!,
          style: f12RegularGrey.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
