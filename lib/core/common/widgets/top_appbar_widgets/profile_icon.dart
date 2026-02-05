import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/settings/settings.dart';

import 'package:vfoods/features/admin/settings/views/screen_widget/admin_info_widgets.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/customer_support.dart';

class AppBarProfileIcon extends StatefulWidget {
  const AppBarProfileIcon({super.key});

  @override
  State<AppBarProfileIcon> createState() => _AppBarProfileIconState();
}

class _AppBarProfileIconState extends State<AppBarProfileIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller with 1.2 second duration
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Opacity animation: fade from 1.0 to 0.3 and back
    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.3,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Scale animation: subtle pulse from 1.0 to 1.3 and back
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Start the repeating animation
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AdminSocketService controller = Get.find<AdminSocketService>();

    return PopupMenuButton<int>(
      offset: const Offset(0, 35),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      color: Colors.white,
      tooltip: 'Account',
      onSelected: (value) {
        switch (value) {
          case 1: // Profile
            Get.to(() => const AdminInfoWidget());
            break;
          case 2: // Support
            Get.to(() => const AdminSupportScreen());
            break;
          case 3: // Settings
            final dashboardController = Get.find<DashboardController>();
            dashboardController.selectedScreen(HomeScreenType.settings);
            Get.offAll(() => const SettingScreen(),
                binding: BindingsBuilder.put(() => AdminProfileController()));
            break;
          case 4: // Logout
            Get.find<AuthController>().logOut();
            break;
        }
      },
      itemBuilder: (context) => [
        _buildMenuItem(1, Icons.person_outline, "Profile"),
        _buildMenuItem(2, Icons.support_agent, "Support"),
        _buildMenuItem(3, Icons.settings_outlined, "Settings"),
        _buildMenuItem(4, Icons.logout_rounded, "Logout", isDestructive: true),
      ],
      child: HoverWidget(
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: isHovered
                ? (Matrix4.identity()..scale(1.1))
                : Matrix4.identity(),
            child: Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.person,
                    color: AppColors.primary,
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 0,
                  child: Obx(() {
                    final isConnected = controller.isConnected();
                    return AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: isConnected ? _opacityAnimation.value : 1.0,
                          child: Transform.scale(
                            scale: isConnected ? _scaleAnimation.value : 1.0,
                            child: CircleAvatar(
                              radius: 4,
                              backgroundColor:
                                  isConnected ? AppColors.green : AppColors.red,
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  PopupMenuItem<int> _buildMenuItem(int value, IconData icon, String text,
      {bool isDestructive = false}) {
    return PopupMenuItem<int>(
      value: value,
      height: 48,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 150),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDestructive ? AppColors.red : AppColors.black,
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDestructive ? AppColors.red : AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
