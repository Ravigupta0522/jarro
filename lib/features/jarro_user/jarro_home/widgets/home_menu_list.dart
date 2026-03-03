import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_food_card.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_loading_widget.dart';

class HomeMenuList extends StatelessWidget {
  final UserOrderController controller;
  const HomeMenuList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) {
        return const UserLoadingWidget(message: AppStrings.loading);
      }
      if (controller.menuList.isEmpty) {
        return const _EmptyMenuState();
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 70.0),
        child: ListView.builder(
          itemCount: controller.menuList.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return UserFoodCard(menuItem: controller.menuList[index]);
          },
        ),
      );
    });
  }
}

class _EmptyMenuState extends StatelessWidget {
  const _EmptyMenuState();

  @override
  Widget build(BuildContext context) {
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
