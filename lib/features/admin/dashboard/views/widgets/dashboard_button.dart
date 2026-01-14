import '../../../../../core/helpers/exports.dart';

class DashboardButton extends StatelessWidget {
  const DashboardButton({
    super.key,
    required this.iconPath,
    required this.itemCount,
    required this.itemName,
    required this.onTap,
    this.width = 200,
    this.gradient,
    this.backgroundColor,
  });

  final String iconPath;
  final String itemCount;
  final String itemName;
  final Function() onTap;
  final double? width;
  final LinearGradient? gradient;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: width ?? 150,
        height: 120,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: gradient,
          color: backgroundColor ?? Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: AutoSizeText(
                    itemCount,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: gradient != null ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    minFontSize: 24,
                  ),
                ),
                if (gradient != null)
                  Icon(
                    Icons.arrow_upward,
                    color: Colors.white.withOpacity(0.8),
                    size: 20,
                  ),
              ],
            ),
            AutoSizeText(
              itemName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: gradient != null
                    ? Colors.white.withOpacity(0.9)
                    : Colors.grey.shade600,
              ),
              maxLines: 2,
              minFontSize: 10,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
