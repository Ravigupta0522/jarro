import 'package:vfoods/core/helpers/exports.dart';

/// Common action button card widget used in settings
/// Provides consistent styling for clickable action cards with icon and text
/// Now includes hover effects for better user interaction
class SettingsActionCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Gradient gradient;
  final VoidCallback onTap;

  const SettingsActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<SettingsActionCard> createState() => _SettingsActionCardState();
}

class _SettingsActionCardState extends State<SettingsActionCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = !Helpers.isDesktop;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        transform: _isHovering
            ? (Matrix4.identity()
              ..translate(0.0, -8.0, 0.0)
              ..scale(1.03))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                _isHovering ? widget.gradient.colors.first : AppColors.primary,
            width: _isHovering ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovering
                  ? widget.gradient.colors.first.withOpacity(0.3)
                  : AppColors.black.withOpacity(0.05),
              blurRadius: _isHovering ? 20 : 10,
              offset: Offset(0, _isHovering ? 12 : 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 10 : 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.all(isMobile ? 8 : 10),
                    decoration: BoxDecoration(
                      gradient: _isHovering ? widget.gradient : null,
                      color: _isHovering
                          ? null
                          : widget.gradient.colors.first.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      widget.icon,
                      color: _isHovering
                          ? Colors.white
                          : widget.gradient.colors.first,
                      size: isMobile ? 22 : 32,
                    ),
                  ),
                  SizedBox(width: isMobile ? 10 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.title,
                          style: isMobile ? f14BoldBlack : f18BoldBlack,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.description,
                          style: isMobile ? f10RegularGrey : f12RegularGrey,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
