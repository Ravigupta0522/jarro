import 'package:flutter/material.dart';
import 'package:vfoods/features/jarro/Recommended/views/burger/burger_item.dart';

import '../../../../../core/common/widgets/sizebox.dart';
import '../../../../../gen/assets.gen.dart';

class HamburgerScreen extends StatelessWidget {
  const HamburgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Humburger"),
        leading: const BackButton(),
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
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
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Smokehouse',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                  isPromo: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Backyard Burger',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Basement',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Basement',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Basement',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Basement',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Basement',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
                verticalSpace10,
                BurgerItemCard(
                  image: Assets.icons.burger.path,
                  title: 'Burger Basement',
                  distance: "1.2 km |",
                  rating: '4.9',
                  reviews: '(2.3k)',
                  price: '\$2.00',
                  isFavorite: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FilterChipWidget extends StatelessWidget {
  final String label;
  const FilterChipWidget({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.green),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        foregroundColor: Colors.green,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      onPressed: () {},
      child: Text(label),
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
