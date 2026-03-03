import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/category_menu_widget.dart';

class HomeCategoryList extends StatelessWidget {
  final UserOrderController controller;
  const HomeCategoryList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) return const SizedBox();

      return SizedBox(
        height: 115,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: controller.foodCategoryList.length,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          separatorBuilder: (_, __) => horizontalSpace10,
          itemBuilder: (context, index) {
            final category = controller.foodCategoryList[index];
            return HomeCategoryItem(category: category);
          },
        ),
      );
    });
  }
}

class HomeCategoryItem extends StatelessWidget {
  final FoodCategory category;
  const HomeCategoryItem({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.to(() => CategoryMenuScreen(category: category)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 110,
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.white,
              AppColors.primary.withOpacity(0.02),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.1),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CategoryIcon(category: category),
            verticalSpace4,
            AutoSizeText(
              category.name ?? '',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              minFontSize: 5,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  final FoodCategory category;
  const _CategoryIcon({required this.category});

  @override
  Widget build(BuildContext context) {
    final hasImage = category.imageUrl != null && category.imageUrl!.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 30,
        backgroundColor: hasImage ? AppColors.transparent : AppColors.grey200,
        backgroundImage: hasImage
            ? NetworkImage(category.imageUrl!)
            : AssetImage(Assets.icons.burger.path) as ImageProvider,
      ),
    );
  }
}
