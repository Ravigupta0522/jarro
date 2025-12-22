import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/payment/payment.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/image_slider.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_food_card.dart';
import '../user_widgets/user_loading_widget.dart';
import 'widgets/category_menu_widget.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => await controller.getMenuList(),
      child: AppScaffold(
        body: Stack(
          children: [
            _mainContent(context),
            Positioned(
              bottom: 120,
              right: 20,
              child: PrimaryButton(
                width: 150,
                onPressed: () {
                  Get.to(
                    () => const PaymentScreen(),
                    binding: BindingsBuilder(() {
                      Get.put(PaymentController());
                    }),
                  );
                },
                text: "QR Code Section",
              ),
            ),
            _cartButton(context),
          ],
        ),
      ),
    );
  }

  /// ---------------- MAIN CONTENT ----------------
  Widget _mainContent(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width < 600
                ? double.infinity
                : 1200,
          ),
          child: Column(
            children: [
              if (Helpers.isDesktop) const UserHeaderWidget(),
              if (Helpers.isDesktop) verticalSpace20 else verticalSpace10,
              _restaurantInfoBox(),
              if (Helpers.isDesktop) verticalSpace10 else verticalSpace5,
              _bannerSlider(),
              verticalSpace15,
              _categoriesAndMenu(),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------------- BOTTOM CART BUTTON ----------------
  Widget _cartButton(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: const CartBottomButton(),
        ),
      ),
    );
  }

  /// ---------------- RESTAURANT INFO ----------------
  Widget _restaurantInfoBox() {
    return Obx(() {
      final restaurant = controller.qrInfoResponse.value?.table?.restaurant;
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: _infoBoxDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _restaurantName(restaurant?.name ?? ''),
            verticalSpace3,
            _restaurantAddress(restaurant?.address ?? ''),
          ],
        ),
      );
    });
  }

  BoxDecoration _infoBoxDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: AppColors.primary.withOpacity(0.18),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withOpacity(0.08),
          blurRadius: 18,
          spreadRadius: 2,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  Widget _restaurantName(String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.restaurant, color: AppColors.primary, size: 20),
        horizontalSpace4,
        Flexible(
          child: Text(
            name.capitalizeFirstLetter(),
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
    );
  }

  Widget _restaurantAddress(String address) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.location_on, color: AppColors.red, size: 18),
        horizontalSpace4,
        Flexible(
          child: AutoSizeText(
            address.capitalizeFirstLetter(),
            style: f14RegularGrey,
            textAlign: TextAlign.center,
            maxLines: 2,
            minFontSize: 8,
            maxFontSize: 12,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// ---------------- BANNER SLIDER ----------------
  Widget _bannerSlider() {
    return HomeBannerSlider(
      banners: [
        Assets.icons.poster1.path,
        Assets.icons.poster2.path,
        Assets.icons.poster3.path,
        Assets.icons.poster4.path,
      ],
    );
  }

  /// ---------------- CATEGORY + MENU ----------------
  Widget _categoriesAndMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _categoryList(),
        verticalSpace15,
        _menuItemList(),
      ],
    );
  }

  /// ---------------- CATEGORIES ----------------
  Widget _categoryList() {
    return Obx(() {
      if (controller.loading.value) return const SizedBox();

      return SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: controller.foodCategoryList.length,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = controller.foodCategoryList[index];
            return _categoryItem(category);
          },
        ),
      );
    });
  }

  Widget _categoryItem(FoodCategory category) {
    return InkWell(
      onTap: () => Get.to(() => CategoryMenuScreen(category: category)),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
        decoration: _categoryBoxDecoration(),
        child: Column(
          children: [
            _categoryIcon(category),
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
    );
  }

  BoxDecoration _categoryBoxDecoration() {
    return BoxDecoration(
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
    );
  }

  Widget _categoryIcon(FoodCategory category) {
    final hasImage = category.imageUrl != null && category.imageUrl!.isNotEmpty;
    return CircleAvatar(
      radius: 25,
      backgroundColor: hasImage ? AppColors.transparent : AppColors.grey200,
      backgroundImage: hasImage
          ? NetworkImage(category.imageUrl!)
          : AssetImage(Assets.icons.burger.path) as ImageProvider,
    );
  }

  /// ---------------- MENU LIST ----------------
  Widget _menuItemList() {
    return Obx(() {
      if (controller.loading.value) {
        return const UserLoadingWidget(message: "Loading...");
      }
      if (controller.menuList.isEmpty) {
        return _emptyMenuState();
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 70.0),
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

  Widget _emptyMenuState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            Assets.lottie.emptyCart.path,
            width: 180,
            height: 180,
            repeat: true,
          ),
          verticalSpace15,
          const Text(AppStrings.noMenuItemFound, style: f16BoldGrey),
        ],
      ),
    );
  }
}
