import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/jarro/add_cart/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/common_food_card.dart';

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
                  _CategoryList(),
                  // _categoriesMenu(),
                  verticalSpace20,
                  // _sectionTitle("Recommended For You", true),
                  verticalSpace10,
                  // _recommendedButtons(),

                  verticalSpace10,
                  _recommendedList(),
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

  Widget _CategoryList() {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.foodCategoryList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return GridView.builder(
        itemCount: controller.foodCategoryList.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, // 👈 ek row me 4 items
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (context, index) {
          final item = controller.foodCategoryList[index];

          return Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.grey[200],
                backgroundImage: item.imageUrl != null
                    ? NetworkImage(item.imageUrl!) as ImageProvider
                    : const AssetImage("assets/icons/burger.png"),
              ),
              const SizedBox(height: 5),
              Text(
                item.name ?? '',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      );
    });
  }

  Widget _categoryIcon(FoodCategory category) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[200],
          backgroundImage: category.imageUrl != null
              ? NetworkImage(category.imageUrl!)
              : AssetImage(Assets.icons.burger.path) as ImageProvider,
        ),
        const SizedBox(height: 5),
        Text(category.name ?? '', style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // Widget _CategoryList() {
  //   return Obx(() {
  //     if (controller.loading.value) {
  //       return const Center(child: CircularProgressIndicator());
  //     }

  //     if (controller.foodCategoryList.isEmpty) {
  //       return const Center(child: Text("No items found"));
  //     }

  //     return GridView.builder(
  //       itemCount: controller.foodCategoryList.length,
  //       shrinkWrap: true,
  //       physics: const NeverScrollableScrollPhysics(),
  //       padding: const EdgeInsets.all(8),
  //       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //         crossAxisCount: 4, // 👈 ek row me 4 item
  //         crossAxisSpacing: 8,
  //         mainAxisSpacing: 8,
  //         childAspectRatio:
  //             0.8, // 👈 height/width ka ratio adjust karne ke liye
  //       ),
  //       itemBuilder: (context, index) {
  //         final item = controller.foodCategoryList[index];

  //         return Card(
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //           elevation: 2,
  //           child: Column(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               // 👇 Category image
  //               if (item.imageUrl != null)
  //                 ClipRRect(
  //                   borderRadius: BorderRadius.circular(8),
  //                   child: Image.network(
  //                     item.imageUrl!,
  //                     height: 50,
  //                     width: 50,
  //                     fit: BoxFit.cover,
  //                   ),
  //                 )
  //               else
  //                 const Icon(Icons.fastfood, size: 40),

  //               const SizedBox(height: 6),

  //               // 👇 Category name
  //               Text(
  //                 item.name ?? '',
  //                 textAlign: TextAlign.center,
  //                 style: const TextStyle(
  //                     fontSize: 12, fontWeight: FontWeight.w500),
  //                 maxLines: 2,
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //             ],
  //           ),
  //         );
  //       },
  //     );
  //   });
  // }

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
