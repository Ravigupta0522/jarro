import 'package:vfoods/features/jarro_user/add_cart/views/my_cart.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/notification_widgets.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/user_profile_widget.dart';

import '../../../../features/jarro_user/jarro_home/widgets/search_menu_widget.dart';
import '../../../helpers/exports.dart';

class UserHeaderWidget extends GetWidget<DashboardController> {
  const UserHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Shader linearGradient = const LinearGradient(
      colors: <Color>[AppColors.primary, AppColors.primaryAmazon],
    ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0));
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Text(
            "JARRo",
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              fontStyle: FontStyle.italic,
              foreground: Paint()..shader = linearGradient,
              shadows: const [
                Shadow(
                  offset: Offset(2, 2),
                  blurRadius: 6,
                  color: Colors.black26,
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: [
              IconButton(
                onPressed: () => Get.to(() => const SearchMenuScreen(),
                    binding: BindingsBuilder.put(() => UserOrderController())),
                color: AppColors.primary,
                icon: const Icon(Icons.search),
              ),
              IconButton(
                onPressed: () => Get.to(() => const NotificationScreen()),
                color: AppColors.primary,
                icon: const Icon(Icons.notifications_none),
              ),
              IconButton(
                onPressed: () => Get.to(() => const CartScreen()),
                color: AppColors.primary,
                icon: const Icon(Icons.add_shopping_cart),
              ),
            ],
          )
        ],
      ),
    );
  }
}
