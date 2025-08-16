import 'package:vfoods/core/helpers/exports.dart';

class OordrSammry extends StatelessWidget {
  final String image;
  final String title;
  final String price;
  final String rating;
  final String reviews;

  final bool isFavorite;

  final bool isPromo;

  const OordrSammry(
      {super.key,
      required this.image,
      required this.title,
      required this.price,
      required this.rating,
      required this.reviews,
      required this.isFavorite,
      this.isPromo = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Get.to(FoodDetailsScreen());
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.grey.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      )),
                  verticalSpace5,
                  Row(
                    children: [
                      verticalSpace5,
                      const Icon(Icons.star, size: 14, color: Colors.orange),
                      verticalSpace5,
                      Text(rating, style: const TextStyle(fontSize: 12)),
                      verticalSpace5,
                      Text(reviews,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          )),
                    ],
                  ),
                  verticalSpace5,
                  Text(price)
                ],
              ),
            ),
            verticalSpace10,
            Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.pink,
            ),
            Column(
              children: [
                Text('1x', style: TextStyle(color: Colors.green)),
                Icon(Icons.edit, color: Colors.green, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
