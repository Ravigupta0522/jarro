import 'package:vfoods/core/helpers/exports.dart';

class UserCommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color backgroundColor;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const UserCommonAppBar({
    super.key,
    required this.title,
    this.backgroundColor = AppColors.green,
    this.onBack,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 1,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.white),
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
      ),
      title: Text(title, style: f18BoldWhite),
      centerTitle: false,
      actions: actions ??
          [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Image.asset(
                Assets.icons.logo.path,
                height: 50,
              ),
            ),
          ],
    );
  }
}
