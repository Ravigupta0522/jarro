import 'package:vfoods/core/helpers/exports.dart';

class DashboardMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double width;

  const DashboardMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      onTap: onTap,
      builder: (isHovered) {
        return SizedBox(
          width: width,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            transform: isHovered
                ? (Matrix4.identity()
                  ..translate(0.0, -6.0, 0.0)
                  ..scale(1.02))
                : Matrix4.identity(),
            constraints: const BoxConstraints(minHeight: 100),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  isHovered ? color.withOpacity(0.05) : color.withOpacity(0.02),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isHovered ? color.withOpacity(0.3) : AppColors.border,
                width: isHovered ? 2 : 1.5,
              ),
              boxShadow: [
                // Primary shadow
                BoxShadow(
                  color: isHovered
                      ? color.withOpacity(0.15)
                      : Colors.black.withOpacity(0.04),
                  blurRadius: isHovered ? 20 : 10,
                  offset: Offset(0, isHovered ? 10 : 5),
                  spreadRadius: 0,
                ),
                // Secondary shadow for depth
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: isHovered ? 12 : 6,
                  offset: Offset(0, isHovered ? 3 : 2),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Subtle background pattern
                  Positioned(
                    right: -20,
                    top: -20,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 350),
                      opacity: isHovered ? 0.08 : 0.04,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              color.withOpacity(0.2),
                              color.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                style: f14RegularGrey.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                  height: 1.4,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              verticalSpace8,
                              Text(
                                value,
                                style: f20BoldBlack.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.black,
                                  letterSpacing: -0.5,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        horizontalSpace15,
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          width: isHovered ? 52 : 48,
                          height: isHovered ? 52 : 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                color.withOpacity(0.95),
                                color,
                                color.withOpacity(0.85),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.4),
                                blurRadius: isHovered ? 16 : 12,
                                offset: Offset(0, isHovered ? 6 : 4),
                                spreadRadius: 0,
                              ),
                              BoxShadow(
                                color: color.withOpacity(0.2),
                                blurRadius: isHovered ? 8 : 4,
                                offset: const Offset(0, 2),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: Center(
                            child: AnimatedRotation(
                              duration: const Duration(milliseconds: 350),
                              turns: isHovered ? 0.05 : 0,
                              child: Icon(
                                icon,
                                color: Colors.white,
                                size: isHovered ? 26 : 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
