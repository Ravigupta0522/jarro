import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_food_card.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/search_menu_widget.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';

import 'widgets/category_menu_widget.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await controller.getMenuList();
      },
      child: AppScaffold(
        body: Column(
          children: [
            SearchBar(),
            verticalSpace15,
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryList(),
                    verticalSpace15,
                    menuItemList(),
                  ],
                ),
              ),
            ),
            const CartBottomButton(),
          ],
        ),
      ),
    );
  }

  /// ---------------- SEARCH BAR ----------------

  Widget SearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: AppTextField(
        readOnly: true,
        onTap: () {
          controller.resetAllFilters();
          Get.to(
            () => const SearchMenuScreen(),
            binding: BindingsBuilder(() {
              Get.put(AppMenuController());
            }),
          );
        },
        hintText: AppStrings.searchMenu,
        hintStyle: f14RegularGrey,
        suffixIcon: Icons.search,
        suffixIconColor: Colors.grey,
      ),
    );
  }

  /// ---------------- CATEGORIES ----------------
  Widget CategoryList() {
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
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = controller.foodCategoryList[index];
            return _buildCategoryItem(category);
          },
        ),
      );
    });
  }

  Widget _buildCategoryItem(FoodCategory category) {
    return InkWell(
      onTap: () => Get.to(() => CategoryMenuScreen(category: category)),
      child: SizedBox(
        width: 100,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor:
                    category.imageUrl != null && category.imageUrl!.isNotEmpty
                        ? AppColors.transparent
                        : AppColors.grey200,
                backgroundImage:
                    (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                        ? NetworkImage(category.imageUrl!)
                        : AssetImage(Assets.icons.burger.path) as ImageProvider,
              ),
              verticalSpace3,
              AutoSizeText(
                category.name ?? '',
                style: f12RegularBlack,
                textAlign: TextAlign.center,
                maxLines: 2,
                minFontSize: 10,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------------- MENU LIST ----------------
  Widget menuItemList() {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.menuList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: ListView.builder(
          itemCount: controller.menuList.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final menuItem = controller.menuList[index];
            return UserFoodCard(menuItem: menuItem);
          },
        ),
      );
    });
  }
}
