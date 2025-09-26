import '../../../../core/helpers/exports.dart';

class FilterChipButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool selected;
  final VoidCallback? onClear;

  const FilterChipButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
    this.selected = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: selected
                      ? AppColors.green.withOpacity(0.3)
                      : AppColors.green,
                  width: 1.5),
              color: selected ? AppColors.green : AppColors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon,
                      size: 16,
                      color: selected ? AppColors.white : AppColors.green),
                  horizontalSpace5,
                ],
                AutoSizeText(
                  label,
                  style: selected ? f14RegularWhite : f14RegularGreen,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  minFontSize: 10,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        // ❌ Cross button at top-right
        if (selected && onClear != null)
          Positioned(
            top: -6,
            right: -6,
            child: InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 12,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
