import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/add_cart/views/add_cart.dart';
import 'package:vfoods/features/jarro/food_details/views/food_details_widgets.dart';

class PromoFoodCard extends StatelessWidget {
  final String image;
  final String tag;
  final String title;

  final String rating;
  final String reviews;
  final String price;

  final bool isFavorite;

  const PromoFoodCard({
    super.key,
    required this.image,
    required this.tag,
    required this.title,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.to(FoodDetailsScreen());
      },
      child: Container(
        width: 200,
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  child: Image.asset(image,
                      width: double.infinity, height: 150, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(tag, style: f12SemiboldWhite),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  horizontalSpace10,
                  Row(
                    children: [
                      verticalSpace5,
                      const Icon(Icons.star, color: AppColors.orange, size: 14),
                      horizontalSpace5,
                      Text(rating, style: const TextStyle(fontSize: 12)),
                      verticalSpace5,
                      Text(reviews, style: f10RegularGrey)
                    ],
                  ),
                  verticalSpace10,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(price,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                          verticalSpace5,
                        ],
                      ),
                      const Icon(Icons.favorite_border, color: AppColors.red)
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
