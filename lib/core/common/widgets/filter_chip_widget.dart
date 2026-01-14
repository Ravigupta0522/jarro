import 'package:vfoods/core/common/widgets/hover_widget.dart';
import 'package:vfoods/core/helpers/exports.dart';

class CategoryFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final int? count;
  final VoidCallback? onTap;
  final Color? selectedColor; // Custom selected color

  const CategoryFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.count,
    this.onTap,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      onTap: onTap,
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -3.0, 0.0))
              : Matrix4.identity(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (selectedColor ?? AppColors.green)
                      : AppColors.grey200,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isHovered
                      ? [
                          BoxShadow(
                            color: (isSelected
                                    ? (selectedColor ?? AppColors.green)
                                    : AppColors.black)
                                .withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppColors.white : AppColors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (count != null)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.black87,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                    child: Text(
                      count.toString(),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
