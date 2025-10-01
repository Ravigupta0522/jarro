import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/image_slider.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_food_card.dart';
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
        body: Stack(
          children: [
            Column(
              children: [
                _buildRestaurantInfoBox(controller),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: HomeBannerSlider(
                    banners: [
                      Assets.icons.poster1.path,
                      Assets.icons.poster2.path,
                      Assets.icons.poster3.path,
                      Assets.icons.poster4.path
                    ],
                  ),
                ),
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
              ],
            ),

            // 👇 Floating cart button
            const Positioned(
              bottom: 10,
              left: 16,
              right: 16,
              child: CartBottomButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantInfoBox(UserOrderController controller) {
    return Obx(
      () {
        final restaurant = controller.qrInfoResponse.value?.table?.restaurant;
        return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Restaurant Name
                Text(
                  (restaurant?.name ?? '').capitalizeFirstLetter(),
                  style: f24BoldBlack,
                  textAlign: TextAlign.center,
                ),
                verticalSpace3,
                // Address
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: double.infinity,
                    ),
                    child: AutoSizeText(
                      (restaurant?.address ?? '').capitalizeFirstLetter(),
                      style: f14RegularGrey,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      minFontSize: 13,
                      maxFontSize: 14,
                      overflowReplacement: Text(
                        (restaurant?.address ?? '').capitalizeFirstLetter(),
                        style: f14RegularGrey,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ),
                ),
              ],
            ));
      },
    );
  }

  /// ---------------- CATEGORIES ----------------
  // ignore: non_constant_identifier_names
  Widget CategoryList() {
    return Obx(() {
      if (controller.loading.value) {
        return const SizedBox();
      }
      if (controller.foodCategoryList.isEmpty) {
        return const Center(child: Text(AppStrings.noCategoryfound));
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
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.grey300),
            boxShadow: [
              BoxShadow(
                color: AppColors.grey.withOpacity(0.1),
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
