import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vfoods/core/common/widgets/buttons.dart';
import 'package:vfoods/features/jarro/food_details/views/food_detailInfo_widgets.dart';
import 'package:vfoods/features/jarro/food_details/views/offer_available_widgets.dart';
import 'package:vfoods/features/jarro/food_details/views/rating_reviews_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/promo_card_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/recommended_item.dart';

import '../../../../core/common/widgets/sizebox.dart';
import '../../../../gen/assets.gen.dart';
import '../../add_cart/views/cheakout_widgets.dart';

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
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Arrow
                    InkWell(
                      onTap: () {
                        //Get.to(() => FoodDetailInfoScreen());
                        Get.to(FoodDetailInfoScreen());
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Big Garden Salad',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Rating
                    InkWell(
                      onTap: () {
                        //Get.to(() => RatingsReviewsPage());
                        Get.to(RatingsReviewsPage());
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: 18),
                              SizedBox(width: 4),
                              Text('4.8'),
                              SizedBox(width: 4),
                              Text(
                                '(4.8k reviews)',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Distance and delivery
                    const Row(
                      children: [
                        SizedBox(width: 12),
                        SizedBox(width: 12),
                        SizedBox(width: 4),
                        Text('\$2.00'),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Offers available
                    InkWell(
                      onTap: () {
                        // Get.to(() => OffersPage());
                        Get.to(OffersPage());
                      },
                      child: const Row(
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
                    ),
                    verticalSpace20,
                    PrimaryButton(
                      onPressed: () {
                        Get.to(CheckoutUI());
                      },
                      text: 'Add to Basket - \$${(12.0).toStringAsFixed(2)}',
                    ),
                    verticalSpace10,
                    verticalSpace10,
                    verticalSpace10,
                    // For You
                    const Text(
                      'For You',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Horizontal Scroll
                    const SizedBox(
                      height: 270,
                      child: Row(
                        children: [
                          Expanded(child: PromoFoodList()),
                        ],
                      ),
                    ),
                    verticalSpace10,
                    verticalSpace10,
                    verticalSpace10,
                    const Text(
                      'Menu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Horizontal Scroll
                    const SizedBox(
                      height: 270,
                      child: Row(
                        children: [
                          Expanded(child: FoodList()),
                        ],
                      ),
                    ),
                    verticalSpace10,
                    verticalSpace10,
                    verticalSpace10,
                    const Text(
                      'Drink',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Horizontal Scroll
                    const SizedBox(
                      height: 270,
                      child: Row(
                        children: [
                          Expanded(child: FoodList()),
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

class FoodList extends StatelessWidget {
  const FoodList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (_, index) => RecommendedFoodCard(
        image: Assets.icons.pizza.path,
        title: 'Vegetarian Noodles',
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        isFavorite: true,
      ),
    );
  }
}
