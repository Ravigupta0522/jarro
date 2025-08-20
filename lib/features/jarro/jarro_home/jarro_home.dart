import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/add_cart/views/add_cart.dart';
import 'package:vfoods/features/jarro/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/common_food_card.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isUserApp: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // _searchBar(),
            // verticalSpace20,
            // _specialOffersHeader(),
            // verticalSpace10,
            // const DiscountBannerSlider(),
            verticalSpace20,
            _categoriesMenu(),
            verticalSpace20,
            // _sectionTitle("Recommended For You", true),
            verticalSpace10,
            // _recommendedButtons(),
            ElevatedButton(
                onPressed: (() {
                  Get.to(() => const CartScreen());
                }),
                child: const Text("See All")),
            verticalSpace10,
            _recommendedList(),
          ],
        ),
      ),
      bottomNavigationBar: const CartBottomBar(),
    );
  }

  // /// ---------------- SEARCH ----------------
  // Widget _searchBar() {
  //   return InkWell(
  //     onTap: () => Get.to(() => const SearchCuisineScreen()),
  //     child: const IgnorePointer(
  //       ignoring: true,
  //       child: AppTextField(
  //         hintText: 'What are you craving?',
  //         prefixIcon: Icons.search,
  //       ),
  //     ),
  //   );
  // }

  /// ---------------- CATEGORIES ----------------
  Wrap _categoriesMenu() {
    return Wrap(
      spacing: 15,
      runSpacing: 20,
      children: [
        _categoryIcon("Hambur.."),
        _categoryIcon("Pizza"),
        _categoryIcon("More"),
        _categoryIcon("Drinks"),
        _categoryIcon("Dessert"),
      ],
    );
  }

  Widget _categoryIcon(String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[200],
          backgroundImage: AssetImage(Assets.icons.burger.path),
        ),
        verticalSpace5,
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  /// ---------------- RECOMMENDED LIST ----------------
  Widget _recommendedList() {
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
            onQuantityChanged: (p0) => controller.onQuantityChanged(p0, index),
          );
        },
      );
    });
  }
}
