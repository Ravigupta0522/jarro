import 'package:flutter/material.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/promo_card_widgets.dart';

import '../../../../gen/assets.gen.dart';

class FoodDetailsScreen extends StatelessWidget {
  const FoodDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Image with favorite/share icons
              Stack(
                children: [
                  Image.asset(
                    Assets.icons.burger.path, // Replace with your image
                    width: double.infinity,
                    height: 350,
                    fit: BoxFit.cover,
                  ),
                  const Positioned(
                    top: 16,
                    left: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: BackButton(),
                    ),
                  ),
                  const Positioned(
                    top: 16,
                    right: 60,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.favorite_border),
                    ),
                  ),
                  const Positioned(
                    top: 16,
                    right: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.share),
                    ),
                  ),
                ],
              ),

              // Item Details
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Arrow
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Big Garden Salad',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    SizedBox(height: 10),

                    // Rating
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18),
                        SizedBox(width: 4),
                        Text('4.8'),
                        SizedBox(width: 4),
                        Text('(4.8k reviews)',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Distance and delivery
                    Row(
                      children: [
                        //Icon(Icons.location_on, size: 18, color: Colors.green),
                        //SizedBox(width: 4),
                        //Text('2.4 km'),
                        SizedBox(width: 12),
                        // Text('Delivery Now'),
                        SizedBox(width: 12),
                        // Icon(Icons.directions_bike,
                        //     size: 18, color: Colors.green),
                        SizedBox(width: 4),
                        Text('\$2.00'),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Offers available
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.local_offer, color: Colors.green),
                            SizedBox(width: 6),
                            Text("Offers are available"),
                          ],
                        ),
                        Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    SizedBox(height: 24),

                    // For You
                    Text(
                      'For You',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12),

                    // Horizontal Scroll
                    SizedBox(
                      height: 270,
                      child: Row(
                        children: [
                          Expanded(child: PromoFoodList()),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

//   Widget foodCard(String image, String label) {
//     return Container(
//       width: 120,
//       margin: const EdgeInsets.only(right: 12),
//       child: Stack(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(12),
//             child:
//                 Image.asset(image, fit: BoxFit.cover, height: 140, width: 120),
//           ),
//           if (label.isNotEmpty)
//             Positioned(
//               top: 8,
//               left: 8,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: Colors.green,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Text(label,
//                     style: const TextStyle(color: Colors.white, fontSize: 10)),
//               ),
//             )
//         ],
//       ),
//     );
//   }
}

class PromoFoodList extends StatelessWidget {
  const PromoFoodList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (_, index) => const PromoFoodCard(
        image: 'assets/icons/burger.jpg',
        tag: 'PROMO',
        title: 'Mixed Salad Bonb...',
        rating: '4.8',
        reviews: '(1.2k)',
        price: '\$6.00',
        isFavorite: true,
      ),
    );
  }
}
