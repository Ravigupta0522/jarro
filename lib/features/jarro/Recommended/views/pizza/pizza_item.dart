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
