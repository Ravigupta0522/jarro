import 'package:vfoods/core/helpers/exports.dart';

/// Reusable rounded card container used across preparation details widgets.
Widget prepCard({
  required Widget child,
  Color color = AppColors.white,
  Border? border,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: border ??
          Border.all(color: AppColors.grey.withOpacity(0.1), width: 1),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withOpacity(0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: AppColors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

/// A label + value price row used in the charges summary.
class PrepPriceRow extends StatelessWidget {
  final String title;
  final String value;
  final bool bold;

  const PrepPriceRow({
    super.key,
    required this.title,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: bold
                ? f16BoldBlack.copyWith(
                    fontSize: 17, fontWeight: FontWeight.w700)
                : f15RegularBlack.copyWith(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: bold
                ? f16BoldBlack.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w300,
                    color: AppColors.green,
                  )
                : f15RegularBlack.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.black87,
                  ),
          ),
        ],
      ),
    );
  }
}
