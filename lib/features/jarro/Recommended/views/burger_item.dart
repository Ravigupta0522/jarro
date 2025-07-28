import 'package:vfoods/core/helpers/exports.dart';

class BurgerItemCard extends StatelessWidget {
  final String image;
  final String title;
  final String distance;
  final String price;
  final String rating;
  final String reviews;

  final bool isFavorite;
  final bool isPromo;

  const BurgerItemCard({
    super.key,
    required this.image,
    required this.title,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.isFavorite,
    required this.distance,
    this.isPromo = false,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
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
          if (isPromo)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text("PROMO", style: f10boldWhite),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: f16BoldBlack),
                verticalSpace5,
                Row(
                  children: [
                    verticalSpace5,
                    Text(distance, style: f12RegularBlack),
                    verticalSpace5,
                    const Icon(Icons.star, size: 14, color: Colors.orange),
                    verticalSpace5,
                    Text(rating, style: f12RegularBlack),
                    verticalSpace5,
                    Text(reviews, style: f12RegularGrey),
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
          )
        ],
      ),
    );
  }
}
