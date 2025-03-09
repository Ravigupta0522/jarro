import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';

class CategoryCard extends StatelessWidget {
  final Category category;

  const CategoryCard({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary)),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primary,
            radius: 20,
            child: Icon(
              Icons.food_bank_outlined,
              color: AppColors.white,
            ),
          ),
          horizontalSpace10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(category.name ?? "", style: f16BoldBoldGrey),
                const Text("12 items", style: f15RegularBlack),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
