import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/image_slider.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_food_card.dart';
import 'package:vfoods/features/jarro_user/payment/controller/payment_controller.dart';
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
            SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width < 600
                        ? double.infinity
                        : 1200,
                  ),
                  child: Column(
                    children: [
                      _buildRestaurantInfoBox(controller),
                      verticalSpace4,
                      HomeBannerSlider(
                        banners: [
                          Assets.icons.poster1.path,
                          Assets.icons.poster2.path,
                          Assets.icons.poster3.path,
                          Assets.icons.poster4.path
                        ],
                      ),
                      verticalSpace15,
                      PrimaryButton(
                          onPressed: () {
                            var ctrl = Get.put(PaymentController());
                            ctrl.launchUPI();
                          },
                          text: "Test Button"),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CategoryList(),
                          verticalSpace15,
                          menuItemList(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: const CartBottomButton(),
                ),
              ),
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
          margin: const EdgeInsets.symmetric(horizontal: 10),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppColors.primary.withOpacity(0.18), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.08),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.restaurant,
                      color: AppColors.primary, size: 20),
                  horizontalSpace4,
                  Flexible(
                    child: Text(
                      (restaurant?.name ?? '').capitalizeFirstLetter(),
                      style: f20BoldBlack.copyWith(
                        color: AppColors.primary,
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
              verticalSpace3,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, color: AppColors.red, size: 18),
                  horizontalSpace4,
                  Flexible(
                    child: AutoSizeText(
                      (restaurant?.address ?? '').capitalizeFirstLetter(),
                      style: f14RegularGrey,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      minFontSize: 8,
                      maxFontSize: 12,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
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
