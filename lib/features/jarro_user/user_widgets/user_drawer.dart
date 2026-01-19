import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/feedback/feedback_screen.dart';
import 'package:vfoods/features/jarro_user/notifications/user_notification_widgets.dart';
import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_controller.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';

import 'package:vfoods/features/jarro_user/full_menu/view/full_menu_screen.dart';

class UserDrawer extends StatelessWidget {
  const UserDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final userName = StorageService().userFullName ?? 'Guest User';
    final userMobile = StorageService().userMobile ?? 'Not Available';

    return Drawer(
      backgroundColor: AppColors.white,
      child: SafeArea(
        child: Column(
          children: [
            // User Profile Section
            _buildUserProfile(userName, userMobile),
            const Divider(height: 1, thickness: 1),

            // Menu Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuItem(
                    icon: Icons.menu_book,
                    title: 'Full Menu',
                    onTap: () {
                      Get.back(); // Close drawer
                      Get.to(() => const FullMenuScreen());
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.receipt_long,
                    title: 'Your Bills',
                    onTap: () {
                      Get.back(); // Close drawer
                      _navigateToInvoices();
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications,
                    title: 'Notifications',
                    onTap: () {
                      Get.back(); // Close drawer
                      _navigateToNotifications();
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.feedback,
                    title: 'Feedback',
                    onTap: () {
                      Get.back(); // Close drawer
                      Get.to(() => const FeedbackScreen());
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildMenuItem(
                    icon: Icons.info_outline,
                    title: 'About',
                    onTap: () {
                      Get.back(); // Close drawer
                      _showAboutDialog();
                    },
                  ),
                ],
              ),
            ),

            // App Version
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Version 1.0.0',
                style: f12RegularGrey,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================== USER PROFILE SECTION ==================
  Widget _buildUserProfile(String name, String mobile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Avatar
          const CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.white,
            child: Icon(
              Icons.person,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          verticalSpace15,

          // User Name
          Text(
            name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          verticalSpace5,

          // User Mobile
          Row(
            children: [
              const Icon(
                Icons.phone,
                size: 16,
                color: AppColors.white,
              ),
              horizontalSpace5,
              Text(
                mobile,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ================== MENU ITEM ==================
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.grey,
      ),
      onTap: onTap,
    );
  }

  /// ================== NAVIGATION METHODS ==================
  void _navigateToInvoices() {
    final invoiceController = UserInvoiceController();
    invoiceController.userNameController.text =
        StorageService().userFullName ?? '';
    invoiceController.userMobileController.text =
        StorageService().userMobile ?? '';

    showUserDetailsDialogForInvoice(invoiceController);
  }

  void _navigateToNotifications() {
    final savedName = StorageService().userFullName;
    final savedMobile = StorageService().userMobile;

    showUserDetailsDialog(
      savedName: savedName,
      savedMobile: savedMobile,
      messageText: ' to receive notifications',
      onConfirm: (name, mobile) {
        // Connect socket with user details
        UserSocketService.instance.ensureConnection(
          mobile: mobile,
          name: name,
        );

        // Navigate to notification screen
        Get.to(
          () => const UserNotificationScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<NotificationController>(() => NotificationController());
          }),
        );
      },
    );
  }

  void _showAboutDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.restaurant, color: AppColors.primary),
            horizontalSpace10,
            const Text('About JARRo'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'JARRo - Your Digital Restaurant Companion',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            verticalSpace10,
            const Text(
              'Scan, Order, and Enjoy!\n\nMaking dining experiences seamless and delightful.',
              style: f14RegularGrey,
            ),
            verticalSpace15,
            const Text(
              '© 2026 JARRo. All rights reserved.',
              style: f12RegularGrey,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
