import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/cart_add_more_row.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/cart_bottom_summary.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/cart_empty_widget.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/cart_instructions_button.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/cart_item_tile.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';

class MyCartScreen extends GetView<UserOrderController> {
  const MyCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const UserAppBarWithDrawer(
        showBackButton: true,
        title: AppStrings.myCart,
      ),
      body: Obx(() {
        if (controller.menuCartList.isEmpty) return const CartEmptyWidget();
        return SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: controller.menuCartList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) => CartItemTile(
                    controller: controller,
                    menuItem: controller.menuCartList[index],
                  ),
                ),
                verticalSpace15,
                const CartAddMoreRow(),
                verticalSpace10,
                CartInstructionsButton(controller: controller),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: CartBottomSummary(controller: controller),
    );
  }
}
