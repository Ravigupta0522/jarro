import 'package:vfoods/core/common/widgets/top_appbar_widgets/sync_icon_widget.dart';
import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_notification_icon.dart';
import 'package:vfoods/core/helpers/exports.dart';

class UserAppBarWithDrawer extends StatelessWidget
    implements PreferredSizeWidget {
  final bool showBackButton;
  final String? title;
  final List<Widget>? actions;
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const UserAppBarWithDrawer({
    super.key,
    this.showBackButton = false,
    this.title,
    this.actions,
    this.scaffoldKey,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.1),
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.primary),
              onPressed: () => Get.back(),
            )
          : IconButton(
              icon: const Icon(Icons.menu, color: AppColors.primary),
              onPressed: () {
                if (scaffoldKey?.currentState != null) {
                  scaffoldKey!.currentState!.openDrawer();
                }
              },
            ),
      title: title != null
          ? Text(
              title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            )
          : Text(
              AppStrings.appName.tr,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 232, 135, 0),
                      Color.fromARGB(172, 100, 42, 0)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                shadows: const [
                  Shadow(
                    offset: Offset(2, 2),
                    blurRadius: 4,
                    color: Colors.black26,
                  ),
                ],
              ),
            ),
      actions: actions ??
          [
            const SyncIconWidget(),
            horizontalSpace10,
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: UserNotificationIcon(),
            ),
            horizontalSpace5,
          ],
    );
  }
}
