import 'package:google_fonts/google_fonts.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/my_cart.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/notification_widgets.dart';
import 'package:vfoods/features/jarro_user/invoice/user_invoice_screen.dart';

import '../../../../features/jarro_user/jarro_home/widgets/search_menu_widget.dart';
import '../../../helpers/exports.dart';

class UserHeaderWidget extends GetWidget<DashboardController> {
  const UserHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "JARRo",
            style: GoogleFonts.oleoScript(
              fontSize: 35,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [AppColors.accentPurple, Color(0xFFAB47BC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
              shadows: const [
                Shadow(
                  offset: Offset(2, 2),
                  blurRadius: 4,
                  color: Colors.black26,
                ),
                Shadow(
                  offset: Offset(-1, -1),
                  blurRadius: 2,
                  color: Colors.white24,
                ),
              ],
            ),
          ),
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
                onPressed: () => Get.to(() => const UserInvoiceScreen()),
                color: AppColors.primary,
                icon: const Icon(Icons.receipt_long),
                tooltip: 'Invoices',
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
