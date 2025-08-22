// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:vfoods/features/jarro/jarro_home/widgets/desert_widgets.dart';

// import '../../../../core/common/widgets/sizebox.dart';
// import '../../../../gen/assets.gen.dart';

// class SearchNotFoundScreen extends StatelessWidget {
//   const SearchNotFoundScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: const BackButton(),
//         title: TextField(
//           textInputAction: TextInputAction.search,
//           onSubmitted: (value) {
//             if (value.trim().isNotEmpty) {
// //              Get.to(() => FoodListPage(query: value));
//             }
//           },
//           decoration: InputDecoration(
//             hintText: 'Dessert',
//             filled: true,
//             fillColor: Colors.grey[200],
//             prefixIcon: const Icon(Icons.search, color: Colors.grey),
//             suffixIcon: IconButton(
//               icon: const Icon(Icons.clear, color: Colors.grey),
//               onPressed: () {
//                 // Clear logic if needed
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
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               //Search Bar
//               // 🔍 Search Field
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[100],
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 child: InkWell(
//                   onTap: () {
//                     // Navigate using GetX when tapping anywhere on the search bar
//                     Get.to(
//                         const FoodListPage()); // Replace with your target page
//                   },
//                   borderRadius: BorderRadius.circular(30),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     decoration: BoxDecoration(
//                       color: Colors.grey[100],
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.search, color: Colors.grey),
//                         horizontalSpace10,
//                         const Expanded(
//                           child: Text(
//                             "Search...",
//                             style: TextStyle(color: Colors.grey),
//                           ),
//                         ),
//                         const Padding(
//                           padding: EdgeInsets.all(8.0),
//                           child: Icon(Icons.close, color: Colors.grey),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 // Row(
//                 //   children: [
//                 //     const Icon(Icons.search, color: Colors.grey),
//                 //     horizontalSpace10,
//                 //     Expanded(
//                 //       child: TextField(
//                 //         decoration: const InputDecoration(
//                 //           border: InputBorder.none,
//                 //           hintText: "Search...",
//                 //         ),
//                 //       ),
//                 //     ),
//                 //     IconButton(
//                 //       icon: const Icon(Icons.close, color: Colors.grey),
//                 //       onPressed: () {
//                 //         // clear logic
//                 //       },
//                 //     )
//                 //   ],
//                 // ),
//               ),
//               const SizedBox(height: 16),

//               // Filter Buttons
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   children: [
//                     Wrap(
//                       spacing: 10,
//                       children: [
//                         _chipButton("Filter", Icons.filter_list),
//                         _chipButton("Sort", Icons.sort),
//                         _chipButton("Promo", null),
//                         _chipButton("Self Pick", null),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 40),

//               // Not Found Image & Message
//               Center(
//                 child: Column(
//                   children: [
//                     Image.asset(
//                       Assets.icons.burger.path, // Replace with your asset
//                       height: 180,
//                     ),
//                     const SizedBox(height: 24),
//                     const Text(
//                       'Not Found',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       'Sorry, the keyword you entered cannot be\nfound, please check again or search with\nanother keyword.',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.grey,
//                       ),
//                       textAlign: TextAlign.center,
//                     )
//                   ],
//                 ),
//               )
//             ],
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
