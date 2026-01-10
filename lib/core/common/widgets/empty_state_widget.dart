import 'package:vfoods/core/helpers/exports.dart';

/// A reusable empty state widget that displays when no data is available
///
/// Features:
/// - Optional custom image (defaults to chef illustration)
/// - Customizable title and subtitle
/// - Clean, centered layout
/// - Responsive design
class EmptyStateWidget extends StatelessWidget {
  /// Optional custom image path (asset path)
  /// If null, uses default chef illustration
  final String? imagePath;

  /// Main title text
  /// Example: "No Menu Items Found"
  final String title;

  /// Optional subtitle/description text
  /// Example: "Start by adding your first menu item"
  final String? subtitle;

  /// Optional image width (defaults to 200)
  final double? imageWidth;

  /// Optional image height (defaults to 200)
  final double? imageHeight;

  const EmptyStateWidget({
    super.key,
    this.imagePath,
    required this.title,
    this.subtitle,
    this.imageWidth,
    this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image
            if (imagePath != null)
              Image.asset(
                imagePath!,
                width: imageWidth ?? 200,
                height: imageHeight ?? 200,
                fit: BoxFit.contain,
              )
            else
              // Default chef icon using Icons
              Container(
                width: imageWidth ?? 150,
                height: imageHeight ?? 150,
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.restaurant_menu_rounded,
                  size: 80,
                  color: AppColors.green.withOpacity(0.6),
                ),
              ),

            verticalSpace20,

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black87,
              ),
            ),

            // Subtitle (if provided)
            if (subtitle != null) ...[
              verticalSpace10,
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.grey.withOpacity(0.8),
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
