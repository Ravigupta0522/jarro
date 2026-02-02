import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_food_card.dart';

import '../../../../core/helpers/exports.dart';
import '../../../../core/models/response_model/user_order/user_menu_response.dart';
import '../controller/user_order_controller.dart';

class CategoryMenuScreen extends GetView<UserOrderController> {
  final FoodCategory category;
  const CategoryMenuScreen({required this.category, super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.filteredMenu(categoryId: category.id!);
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: UserAppBarWithDrawer(
        showBackButton: true,
        title: category.name!.capitalizeFirstLetter(),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.filteredMenuList.isEmpty) {
          return const Center(child: Text(AppStrings.noItemFound));
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          itemCount: controller.filteredMenuList.length,
          itemBuilder: (context, index) {
            final menuItem = controller.filteredMenuList[index];
            return UserFoodCard(menuItem: menuItem);
          },
        );
      }),
    );
  }
}
