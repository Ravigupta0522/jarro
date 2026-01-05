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
                      UserSocketService.instance.ensureConnection(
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

/// Generic dialog for user details - can be used for notifications, invoices, etc.
void showUserDetailsDialog({
  String? savedName,
  String? savedMobile,
  required String messageText,
  required Function(String name, String mobile) onConfirm,
}) {
  final nameController = TextEditingController(text: savedName ?? '');
  final mobileController = TextEditingController(text: savedMobile ?? '');

  Get.dialog(
    AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: AppStrings.enterYour),
                  const TextSpan(
                    text: AppStrings.whatsAppNumber,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  TextSpan(text: messageText),
                ],
              ),
              textAlign: TextAlign.center,
              style: f14RegularGrey,
            ),
            verticalSpace20,
            AppTextField(
              textEditingController: nameController,
              hintText: AppStrings.name,
              titleText: AppStrings.name,
              textCapitalization: TextCapitalization.words,
            ),
            verticalSpace20,
            AppTextField(
              textEditingController: mobileController,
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
                        final name = nameController.text.trim();
                        final mobile = mobileController.text.trim();

                        if (name.isEmpty || mobile.isEmpty) {
                          Helpers.showSnackBar(
                              'Please enter both name and mobile number');
                          return;
                        }

                        if (mobile.length != 10) {
                          Helpers.showSnackBar(
                              'Please enter a valid 10-digit mobile number');
                          return;
                        }

                        Get.back(); // Close dialog

                        // Save user info
                        StorageService().setUserInfo([name, mobile]);

                        // Call the confirm callback
                        onConfirm(name, mobile);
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
    ),
  );
}

/// ================= CART ICON WITH BADGE =================
class _CartIconWithBadge extends GetView<UserOrderController> {
  const _CartIconWithBadge();

  @override
  Widget build(BuildContext context) {
    final isMobile = Helpers.isMobile;
    final isTablet = Helpers.isTablet;

    final double iconSize = isMobile ? 22 : (isTablet ? 24 : 26);
    final double badgeFontSize = isMobile ? 10 : (isTablet ? 11 : 12);
    final EdgeInsets badgePadding = isMobile
        ? const EdgeInsets.symmetric(horizontal: 4, vertical: 1)
        : const EdgeInsets.symmetric(horizontal: 6, vertical: 2);
    final EdgeInsets textPadding = isMobile
        ? const EdgeInsets.symmetric(horizontal: 3, vertical: 1)
        : const EdgeInsets.symmetric(horizontal: 4, vertical: 2);

    return Obx(() {
      final totalItems = controller.menuCartList.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

      return IconButton(
        onPressed: () => Get.to(() => const MyCartScreen()),
        color: AppColors.primary,
        padding: isMobile ? const EdgeInsets.all(8) : const EdgeInsets.all(12),
        constraints: BoxConstraints(
          minWidth: isMobile ? 40 : 48,
          minHeight: isMobile ? 40 : 48,
        ),
        icon: Badge(
          label: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: isMobile ? 16 : 18,
              minHeight: isMobile ? 16 : 18,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: textPadding,
                child: Text(
                  '$totalItems',
                  style: TextStyle(
                    fontSize: badgeFontSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          isLabelVisible: totalItems > 0,
          backgroundColor: AppColors.green,
          textColor: AppColors.white,
          padding: badgePadding,
          offset: isMobile ? const Offset(8, -8) : const Offset(10, -10),
          child: Icon(
            Icons.shopping_cart,
            size: iconSize,
          ),
        ),
      );
    });
  }
}
