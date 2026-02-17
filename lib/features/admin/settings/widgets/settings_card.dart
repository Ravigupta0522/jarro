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
      cursor: widget.enableHover
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: _isHovering && isDesktop
            ? (Matrix4.identity()
              ..translate(0.0, -4.0, 0.0)
              ..scale(1.01))
            : Matrix4.identity(),
        padding: widget.padding ?? EdgeInsets.all(isDesktop ? 24 : 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              _isHovering && isDesktop
                  ? AppColors.background.withOpacity(0.5)
                  : AppColors.background.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
          border: Border.all(
            color: _isHovering && isDesktop
                ? (widget.hoverColor ?? AppColors.primary.withOpacity(0.3))
                : (widget.borderColor ?? AppColors.border),
            width: _isHovering && isDesktop ? 2.0 : (widget.borderWidth ?? 1.5),
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovering && isDesktop
                  ? (widget.hoverColor ?? AppColors.primary).withOpacity(0.12)
                  : Colors.black.withOpacity(0.04),
              blurRadius: _isHovering && isDesktop ? 20 : 10,
              offset: Offset(0, _isHovering && isDesktop ? 8 : 4),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: _isHovering && isDesktop ? 10 : 6,
              offset: Offset(0, _isHovering && isDesktop ? 3 : 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
