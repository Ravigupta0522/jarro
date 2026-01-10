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
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (imagePath != null) _buildImage(),
            // Reduced gap
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.black87,
              ),
            ),
            if (subtitle != null) ...[
              verticalSpace10,
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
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

  Widget _buildImage() {
    final isSvg = imagePath!.toLowerCase().endsWith('.svg');
    final width = imageWidth ?? 300;
    final height = imageHeight ?? 300;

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
