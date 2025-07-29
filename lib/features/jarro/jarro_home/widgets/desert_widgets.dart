import 'package:flutter/material.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/desert_foodItem_card.dart';

import '../../../../gen/assets.gen.dart';

class FoodListPage extends StatelessWidget {
  const FoodListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        leading: const BackButton(),
        title: TextField(
          decoration: InputDecoration(
            hintText: 'Dessert',
            filled: true,
            fillColor: Colors.grey[200],
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey),
              onPressed: () {
                // Clear logic
              },
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Wrap(
                    spacing: 10,
                    children: [
                      _chipButton("Filter", Icons.filter_list),
                      _chipButton("Sort", Icons.sort),
                      _chipButton("Promo", null),
                      _chipButton("Self Pick", null),
                    ],
                  ),
                ],
              ),
            ),
            //FilterChipsRow(),
          ),
          const Expanded(child: FoodList()),
        ],
      ),
    );
  }
}

class FoodList extends StatelessWidget {
  const FoodList({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Cupcakin\' Around!',
        distance: '1.4 km',
        rating: '4.8',
        reviews: '(2.8k)',
        price: '\$1.50',
        promo: true,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Special Dessert with Straw...',
        distance: '',
        rating: '',
        reviews: '',
        price: '\$8.50',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Fruit Flavor Color Burger',
        distance: '',
        rating: '',
        reviews: '',
        price: '\$5.00',
        promo: false,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Cupcake Wizard',
        distance: '1.7 km',
        rating: '4.7',
        reviews: '(2.5k)',
        price: '\$2.00',
        promo: false,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Donuts with Chocolate Vani...',
        distance: '',
        rating: '',
        reviews: '',
        price: '\$6.00',
        promo: false,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Dream Day Cakes',
        distance: '2.0 km',
        rating: '4.6',
        reviews: '(1.8k)',
        price: '\$2.00',
        promo: true,
        liked: false,
      ),
    ];

    return ListView.builder(
      itemCount: items.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (_, index) => FoodCard(item: items[index]),
    );
  }
}

Widget _chipButton(String text, IconData? icon) {
  return OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      shape: const StadiumBorder(),
      side: const BorderSide(color: Colors.green),
      foregroundColor: Colors.green,
    ),
    icon: icon != null ? Icon(icon, size: 16) : const SizedBox(),
    label: Text(text),
    onPressed: () {},
  );
}
