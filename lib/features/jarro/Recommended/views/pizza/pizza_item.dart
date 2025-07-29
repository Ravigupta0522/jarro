// import 'package:vfoods/core/helpers/exports.dart';

// class BurgerItemCard extends StatelessWidget {
//   final String image;
//   final String title;
//   final String distance;
//   final String price;
//   final String rating;
//   final String reviews;

//   final bool isFavorite;
//   final bool isPromo;

//   const BurgerItemCard({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.price,
//     required this.rating,
//     required this.reviews,
//     required this.isFavorite,
//     required this.distance,
//     this.isPromo = false,
//   });
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.grey.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       child: Row(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(16),
//             child: Image.asset(
//               image,
//               width: 80,
//               height: 80,
//               fit: BoxFit.cover,
//             ),
//           ),
//           if (isPromo)
//             Positioned(
//               top: 6,
//               right: 6,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: Colors.green,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: const Text("PROMO", style: f10boldWhite),
//               ),
//             ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: f16BoldBlack),
//                 verticalSpace5,
//                 Row(
//                   children: [
//                     verticalSpace5,
//                     Text(distance, style: f12RegularBlack),
//                     verticalSpace5,
//                     const Icon(Icons.star, size: 14, color: Colors.orange),
//                     verticalSpace5,
//                     Text(rating, style: f12RegularBlack),
//                     verticalSpace5,
//                     Text(reviews, style: f12RegularGrey),
//                   ],
//                 ),
//                 verticalSpace5,
//                 Text(price)
//               ],
//             ),
//           ),
//           verticalSpace10,
//           Icon(
//             isFavorite ? Icons.favorite : Icons.favorite_border,
//             color: Colors.pink,
//           )
//         ],
//       ),
//     );
//   }
// }

import 'package:vfoods/core/helpers/exports.dart';

//import '../../../../core/helpers/exports.dart';

class PizzaItem {
  final String image, title, distance, rating, reviews, price;
  final bool promo, liked;

  PizzaItem({
    required this.image,
    required this.title,
    required this.distance,
    required this.rating,
    required this.reviews,
    required this.price,
    this.promo = false,
    this.liked = false,
  });
}

class BurgerItemCard extends StatelessWidget {
  final PizzaItem item;

  const BurgerItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(item.image,
                      width: 80, height: 80, fit: BoxFit.cover),
                ),
                if (item.promo)
                  Positioned(
                    top: 5,
                    left: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00B761),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'PROMO',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  if (item.distance.isNotEmpty)
                    Row(
                      children: [
                        Text(
                          item.distance,
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.star, color: Colors.orange, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '${item.rating} ${item.reviews}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Text(
                    item.price,
                    style: const TextStyle(
                        color: Color(0xFF00B761), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Icon(
              item.liked ? Icons.favorite : Icons.favorite_border,
              color: item.liked ? Colors.pink : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:vfoods/core/helpers/exports.dart';

// class PizzaItemCard extends StatelessWidget {
//   final String image;
//   final String title;
//   final String distance;
//   final String price;
//   final String rating;
//   final String reviews;

//   final bool isFavorite;
//   final bool isPromo;

//   const PizzaItemCard({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.price,
//     required this.rating,
//     required this.reviews,
//     required this.isFavorite,
//     required this.distance,
//     this.isPromo = false,
//   });
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.grey.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       child: Row(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(16),
//             child: Image.asset(
//               image,
//               width: 80,
//               height: 80,
//               fit: BoxFit.cover,
//             ),
//           ),
//           if (isPromo)
//             Positioned(
//               top: 6,
//               right: 6,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: Colors.green,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: const Text("PROMO", style: f10boldWhite),
//               ),
//             ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: f16BoldBlack),
//                 verticalSpace5,
//                 Row(
//                   children: [
//                     verticalSpace5,
//                     Text(distance, style: f12RegularBlack),
//                     verticalSpace5,
//                     const Icon(Icons.star, size: 14, color: Colors.orange),
//                     verticalSpace5,
//                     Text(rating, style: f12RegularBlack),
//                     verticalSpace5,
//                     Text(reviews, style: f12RegularGrey),
//                   ],
//                 ),
//                 verticalSpace5,
//                 Text(price)
//               ],
//             ),
//           ),
//           verticalSpace10,
//           Icon(
//             isFavorite ? Icons.favorite : Icons.favorite_border,
//             color: Colors.pink,
//           )
//         ],
//       ),
//     );
//   }
// }
