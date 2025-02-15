import 'package:vfoods/core/helpers/exports.dart';

class CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final int itemCount;

  const CategoryCard(
      {super.key,
      required this.icon,
      required this.title,
      required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary,
            radius: 20,
            child: Icon(
              icon,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: f16BoldBoldGrey),
                Text("$itemCount items", style: f15RegularBlack),
              ],
            ),
          ),
          IconButton(
              icon: const Icon(Icons.edit, color: AppColors.grey),
              onPressed: () {}),
          IconButton(
              icon: const Icon(Icons.delete, color: AppColors.grey),
              onPressed: () {}),
        ],
      ),
    );
  }
}
