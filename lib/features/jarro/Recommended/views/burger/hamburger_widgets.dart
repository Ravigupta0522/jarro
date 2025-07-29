import 'package:flutter/material.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/desert_foodItem_card.dart';

import '../../../../../gen/assets.gen.dart';
//import '../../../../gen/assets.gen.dart';

class HamburgerScreen extends StatelessWidget {
  const HamburgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("Humburger"),
        leading: const BackButton(),
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
        ],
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
        title: 'Burger Smokhouse',
        distance: '1.4 km |',
        rating: '4.8',
        reviews: '(2.8k)',
        price: '\$1.50',
        promo: true,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Backyard Burgers',
        distance: '1.4 km |',
        rating: '4.8',
        reviews: '(2.8k)',
        price: '\$8.50',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Burger Basement',
        distance: '1.4 km |',
        rating: '4.8',
        reviews: '(2.8k)',
        price: '\$5.00',
        promo: false,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Beefcakes Burger',
        distance: '1.4 km |',
        rating: '4.8',
        reviews: '(2.8k)',
        price: '\$2.00',
        promo: false,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Toasty Buns Burgers',
        distance: '1.4 km |',
        rating: '4.8',
        reviews: '(2.8k)',
        price: '\$6.00',
        promo: false,
        liked: false,
      ),
      FoodItem(
        image: Assets.icons.burger.path,
        title: 'Beefcakes Burger',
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
