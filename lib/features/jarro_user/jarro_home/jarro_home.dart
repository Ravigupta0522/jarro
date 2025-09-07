import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/common_food_card.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/search_menu_widget.dart';
import 'package:vfoods/features/jarro_user/scanner/controller/scanner_controller.dart';
import 'package:vfoods/features/jarro_user/scanner/scanner.dart';
import 'package:vfoods/features/menu/menu_controller.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Column(
        children: [
          _buildSearchBar(),
          verticalSpace15,
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategoryList(),
                  _buildMenuList(),
                ],
              ),
            ),
          ),
          const CartBottomButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const QrScannerScreen(), binding: BindingsBuilder(() {
            Get.put(ScannerController());
          }));
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.qr_code_scanner, color: Colors.white),
      ),
    );
  }

  /// ---------------- SEARCH BAR ----------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: AppTextField(
        readOnly: true,
        onTap: () => Get.to(
          () => const SearchMenuScreen(),
          binding: BindingsBuilder(() {
            Get.put(AppMenuController());
          }),
        ),
        hintText: AppStrings.searchMenu,
        hintStyle: f14RegularLightGrey,
        suffixIcon: Icons.search,
        suffixIconColor: Colors.grey,
      ),
    );
  }

  /// ---------------- CATEGORIES ----------------
  Widget _buildCategoryList() {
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
            final category = controller.foodCategoryList[index];
            return _buildCategoryItem(category);
          },
        ),
      );
    });
  }

  Widget _buildCategoryItem(FoodCategory category) {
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

  /// ---------------- MENU LIST ----------------
  Widget _buildMenuList() {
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
            return RowFoodCard(menuItem: menuItem);
          },
        ),
      );
    });
  }
}
