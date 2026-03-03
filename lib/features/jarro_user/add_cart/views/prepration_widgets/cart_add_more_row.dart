import 'package:vfoods/core/helpers/exports.dart';

class CartAddMoreRow extends StatelessWidget {
  const CartAddMoreRow({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: Get.back,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.add, color: AppColors.green),
          ),
          horizontalSpace5,
          Text(AppStrings.addMoreItems,
              style: f14BoldBlack.copyWith(color: AppColors.green)),
        ],
      ),
    );
  }
}
