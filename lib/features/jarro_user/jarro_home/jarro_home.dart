import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/common_food_card.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _categoryList(),
                  verticalSpace10,
                  menuList(),
                ],
              ),
            ),
          ),
          const CartBottomButton(),
        ],
      ),
    );
  }

  /// ---------------- CATEGORIES ----------------

  Widget _categoryList() {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.foodCategoryList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: controller.foodCategoryList.length,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final item = controller.foodCategoryList[index];
            return _categoryIcon(item);
          },
        ),
      );
    });
  }

  Widget _categoryIcon(FoodCategory category) {
    return SizedBox(
      width: 70,
      child: Column(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor:
                category.imageUrl != null && category.imageUrl!.isNotEmpty
                    ? Colors.transparent
                    : Colors.grey[200],
            backgroundImage:
                (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                    ? NetworkImage(category.imageUrl!)
                    : AssetImage(Assets.icons.burger.path) as ImageProvider,
          ),
          verticalSpace5,
          Text(
            category.name ?? '',
            style: f12RegularBlack,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// ---------------- Menu LIST ----------------
  Widget menuList() {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.menuList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return ListView.builder(
        itemCount: controller.menuList.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final item = controller.menuList[index];

          return RowFoodCard(
            menuItem: item,
            // onQuantityChanged: (p0) =>
            //     controller.onQuantityChanged(p0, item.id!),
          );
        },
      );
    });
  }
}
