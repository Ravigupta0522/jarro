import 'package:google_fonts/google_fonts.dart';
import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_notification_icon.dart';
import 'package:vfoods/features/jarro_user/add_cart/my_cart.dart';
import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_controller.dart';
import 'package:vfoods/features/jarro_user/user_invoice/user_invoice_screen.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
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
              const UserNotificationIcon(),
              IconButton(
                onPressed: () {
                  final invoiceController = UserInvoiceController();
                  invoiceController.userNameController.text =
                      StorageService().userFullName ?? '';
                  invoiceController.userMobileController.text =
                      StorageService().userMobile ?? '';
                  showUserDetailsDialogForInvoice(invoiceController);
                },
                color: AppColors.primary,
                icon: const Icon(Icons.receipt_long),
                tooltip: 'Invoices',
              ),
              const _CartIconWithBadge(),
            ],
          )
        ],
      ),
    );
  }
}

void showUserDetailsDialogForInvoice(UserInvoiceController controller) {
  Get.dialog(
    AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(text: AppStrings.enterYour),
                TextSpan(
                  text: AppStrings.whatsAppNumber,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                TextSpan(text: AppStrings.toReceiveBill),
                TextSpan(text: AppStrings.whatsAppNumberHint),
              ],
            ),
            textAlign: TextAlign.center,
            style: f14RegularGrey,
          ),
          verticalSpace20,
          AppTextField(
            textEditingController: controller.userNameController,
            hintText: AppStrings.name,
            titleText: AppStrings.name,
            textCapitalization: TextCapitalization.words,
          ),
          verticalSpace20,
          AppTextField(
            textEditingController: controller.userMobileController,
            hintText: AppStrings.whatsAppNumber,
            titleText: AppStrings.whatsAppNumber,
            keyboardType: TextInputType.phone,
            textMaxLength: 10,
          ),
          verticalSpace20,
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: PrimaryButton(
                    onPressed: () {
                      Get.back(); // Dialog close
                      StorageService().setUserInfo([
                        controller.userNameController.text.trim(),
                        controller.userMobileController.text.trim()
                      ]);

                      // Connect socket immediately after saving details
                      UserSocketService.instance.initialize(
                        mobile: controller.userMobileController.text.trim(),
                        name: controller.userNameController.text.trim(),
                      );
                      controller.fetchInvoices(
                        controller.userMobileController.text.trim(),
                      );
                      Get.to(() => const UserInvoiceScreen(),
                          binding: BindingsBuilder.put(() => controller));
                    },
                    text: AppStrings.confirm,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// ================= CART ICON WITH BADGE =================
class _CartIconWithBadge extends GetView<UserOrderController> {
  const _CartIconWithBadge();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final totalItems = controller.menuCartList.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

      return IconButton(
        onPressed: () => Get.to(() => const MyCartScreen()),
        color: AppColors.primary,
        icon: Badge(
          label: Text('$totalItems'),
          isLabelVisible: totalItems > 0,
          backgroundColor: AppColors.green,
          textColor: AppColors.white,
          child: const Icon(Icons.shopping_cart),
        ),
      );
    });
  }
}
