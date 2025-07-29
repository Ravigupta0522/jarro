import 'package:flutter/material.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/desert_foodItem_card.dart';

import '../../../../../gen/assets.gen.dart';
//import '../../../../gen/assets.gen.dart';

class PizzaScreen extends StatelessWidget {
  const PizzaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("Pizza"),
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
        image: Assets.icons.pizza.path,
        title: 'Pizza Toss Pizzeria',
        distance: "1.2 km |",
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.pizza.path,
        title: 'Pizza Toss Pizzeria',
        distance: "1.2 km |",
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.pizza.path,
        title: 'Pizza Toss Pizzeria',
        distance: "1.2 km |",
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.pizza.path,
        title: 'Pizza Toss Pizzeria',
        distance: "1.2 km |",
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.pizza.path,
        title: 'Pizza Toss Pizzeria',
        distance: "1.2 km |",
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        promo: false,
        liked: true,
      ),
      FoodItem(
        image: Assets.icons.pizza.path,
        title: 'Pizza Toss Pizzeria',
        distance: "1.2 km |",
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        promo: false,
        liked: true,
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

// import 'package:flutter/material.dart';
// import 'package:vfoods/features/jarro/Recommended/views/pizza/pizza_item.dart';

// import '../../../../../core/common/widgets/sizebox.dart';
// import '../../../../../gen/assets.gen.dart';

// class PizzaScreen extends StatelessWidget {
//   const PizzaScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Pizza"),
//         leading: const BackButton(),
//         actions: const [
//           Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
//         ],
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: [
//                       Wrap(
//                         spacing: 10,
//                         children: [
//                           _chipButton("Filter", Icons.filter_list),
//                           _chipButton("Sort", Icons.sort),
//                           _chipButton("Promo", null),
//                           _chipButton("Self Pick", null),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Pizza Toss Pizzeria',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                   isPromo: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Slice of Heaven',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Golden Globe Pizza',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Tower of Pizza',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Slice of Italy Pizza',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Tower of Pizza',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Tower of Pizza',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//                 verticalSpace10,
//                 PizzaItemCard(
//                   image: Assets.icons.pizza.path,
//                   title: 'Tower of Pizza',
//                   distance: "1.2 km |",
//                   rating: '4.9',
//                   reviews: '(2.3k)',
//                   price: '\$2.00',
//                   isFavorite: true,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class FilterChipWidget extends StatelessWidget {
//   final String label;
//   const FilterChipWidget({super.key, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return OutlinedButton(
//       style: OutlinedButton.styleFrom(
//         side: const BorderSide(color: Colors.green),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         foregroundColor: Colors.green,
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       ),
//       onPressed: () {},
//       child: Text(label),
//     );
//   }
// }

// Widget _chipButton(String text, IconData? icon) {
//   return OutlinedButton.icon(
//     style: OutlinedButton.styleFrom(
//       shape: const StadiumBorder(),
//       side: const BorderSide(color: Colors.green),
//       foregroundColor: Colors.green,
//     ),
//     icon: icon != null ? Icon(icon, size: 16) : const SizedBox(),
//     label: Text(text),
//     onPressed: () {},
//   );
// }
