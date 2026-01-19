import 'package:vfoods/core/helpers/exports.dart';

class ItemCounterButton extends StatelessWidget {
  final int quantity;
  final Function(int) onIncrement;
  final Function(int) onDecrement;
  final double? width;
  final double? height;
  final double? iconSize;
  final TextStyle? textStyle;

  const ItemCounterButton({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.width,
    this.height,
    this.iconSize,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 100,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.green,
        border: Border.all(color: AppColors.primary),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => onDecrement(quantity - 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              child: Text(
                '–',
                style: textStyle ?? f18BoldWhite,
              ),
            ),
          ),
          Text(
            '$quantity',
            style: textStyle ?? f18BoldWhite,
          ),
          InkWell(
            onTap: () => onIncrement(quantity + 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              child: Text(
                '+',
                style: textStyle ?? f18BoldWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
