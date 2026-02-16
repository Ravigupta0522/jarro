import 'package:vfoods/core/helpers/exports.dart';

/// Common card widget used throughout settings screens
/// Provides consistent styling with white background, border, and shadow
/// Now includes hover effect with elevation animation
class SettingsCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderWidth;
  final Color? borderColor;
  final bool enableHover;
  final Color? hoverColor;

  const SettingsCard({
    super.key,
    required this.child,
    this.padding,
    this.borderWidth,
    this.borderColor,
    this.enableHover = true,
    this.hoverColor,
  });

  @override
  State<SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<SettingsCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Helpers.isDesktop;

    return MouseRegion(
      onEnter:
          widget.enableHover ? (_) => setState(() => _isHovering = true) : null,
      onExit: widget.enableHover
          ? (_) => setState(() => _isHovering = false)
          : null,
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        transform: _isHovering
            ? (Matrix4.identity()..translate(0.0, -8.0, 0.0))
            : Matrix4.identity(),
        padding: widget.padding ?? EdgeInsets.all(isDesktop ? 24 : 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovering
                ? (widget.hoverColor ?? Colors.grey.shade400)
                : (widget.borderColor ?? Colors.grey.shade400),
            width: _isHovering ? 2.0 : (widget.borderWidth ?? 1.0),
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovering
                  ? (widget.hoverColor ?? Colors.grey.shade400).withOpacity(0.2)
                  : AppColors.black.withOpacity(0.05),
              blurRadius: _isHovering ? 30 : 20,
              offset: Offset(0, _isHovering ? 15 : 10),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
