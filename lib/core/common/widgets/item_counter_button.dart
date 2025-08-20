import 'package:vfoods/core/helpers/exports.dart';

class ItemCounterButton extends StatelessWidget {
  final int quantity;
  final Function(int) onIncrement;
  final Function(int) onDecrement;

  const ItemCounterButton({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.green,
        border: Border.all(color: AppColors.primary), // Light pink
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => onDecrement(quantity - 1),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text('–', style: f18BoldWhite),
            ),
          ),
          Text(
            '$quantity',
            style: f18BoldWhite,
          ),
          InkWell(
            onTap: () => onIncrement(quantity + 1),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text('+', style: f18BoldWhite),
            ),
          ),
        ],
      ),
    );
  }
}
