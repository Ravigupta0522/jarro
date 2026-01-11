import 'package:vfoods/core/helpers/exports.dart';

class EmptyStateWidget extends StatelessWidget {
  final String? imagePath;
  final String title;
  final String? subtitle;
  final double? imageWidth;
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
    // Get screen width for responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 16 : 24,
          vertical: isSmallScreen ? 20 : 32,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null) _buildImage(context),
            SizedBox(height: isSmallScreen ? 12 : 16),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black87,
                ),
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: isSmallScreen ? 6 : 8),
              Flexible(
                child: Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey.withOpacity(0.8),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final isSvg = imagePath!.toLowerCase().endsWith('.svg');
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    // Smaller default size and responsive sizing
    final defaultSize = isSmallScreen ? 140.0 : 180.0;
    final width = imageWidth ?? defaultSize;
    final height = imageHeight ?? defaultSize;

    if (isSvg) {
      return SvgPicture.asset(
        imagePath!,
        width: width,
        height: height,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => SizedBox(
          width: width,
          height: height,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.green.withOpacity(0.6),
            ),
          ),
        ),
      );
    } else {
      return Image.asset(
        imagePath!,
        width: width,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Error loading image $imagePath: $error');

          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant_menu_rounded,
              size: 100,
              color: AppColors.green.withOpacity(0.6),
            ),
          );
        },
      );
    }
  }
}
