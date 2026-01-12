import 'package:vfoods/core/helpers/exports.dart';

/// Common card widget used throughout settings screens
/// Provides consistent styling with white background, border, and shadow
class SettingsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderWidth;
  final Color? borderColor;

  const SettingsCard({
    super.key,
    required this.child,
    this.padding,
    this.borderWidth,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = Helpers.isDesktop;

    return Container(
      padding: padding ?? EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? AppColors.primary,
          width: borderWidth ?? 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
