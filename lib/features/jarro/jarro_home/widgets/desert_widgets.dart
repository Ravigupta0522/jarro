// import 'package:flutter/material.dart';
// import 'package:vfoods/features/jarro/jarro_home/widgets/common_food_card.dart';

// import '../../../../gen/assets.gen.dart';

// class FoodListPage extends StatelessWidget {
//   const FoodListPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF9F9F9),
//       appBar: AppBar(
//         leading: const BackButton(),
//         title: TextField(
//           decoration: InputDecoration(
//             hintText: 'Dessert',
//             filled: true,
//             fillColor: Colors.grey[200],
//             prefixIcon: const Icon(Icons.search, color: Colors.grey),
//             suffixIcon: IconButton(
//               icon: const Icon(Icons.clear, color: Colors.grey),
//               onPressed: () {
//                 // Clear logic
//               },
//             ),
//             contentPadding: const EdgeInsets.symmetric(vertical: 0),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 children: [
//                   Wrap(
//                     spacing: 10,
//                     children: [
//                       _chipButton("Filter", Icons.filter_list),
//                       _chipButton("Sort", Icons.sort),
//                       _chipButton("Promo", null),
//                       _chipButton("Self Pick", null),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             //FilterChipsRow(),
//           ),
//           const Expanded(child: FoodList()),
//         ],
//       ),
//     );
//   }
// }

// class FoodList extends StatelessWidget {
//   const FoodList({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: 5,
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       itemBuilder: (_, index) => RowFoodCard(
//         image: Assets.icons.pizza.path,
//         title: 'Vegetarian Noodles',
//         rating: '4.9',
//         reviews: '(2.3k)',
//         price: '\$2.00',
//         isFavorite: true,
//       ),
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
