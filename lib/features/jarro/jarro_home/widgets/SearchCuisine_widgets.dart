// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:vfoods/core/common/widgets/sizebox.dart';
// import 'package:vfoods/core/common/theme/colors.dart';
// import 'package:vfoods/core/common/widgets/scaffold.dart';
// import 'package:vfoods/features/jarro/jarro_home/widgets/Search_Not_Found_widgets.dart';

// class SearchCuisineScreen extends StatelessWidget {
//   const SearchCuisineScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final recentSearches = [
//       "Italian Pizza",
//       "Burger King",
//       "Salad",
//       "Vegetarian",
//       "Dessert",
//       "Pancakes"
//     ];

//     final popularCuisines = [
//       "Breakfast",
//       "Snack",
//       "Fast Food",
//       "Beverages",
//       "Chicken",
//       "Noodles",
//       "Rice",
//       "Seafood",
//       "International"
//     ];

//     final allCuisines = ["Bakery & Cake", "Dessert", "Pizza"];

//     return AppScaffold(
//       isUserApp: true,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               InkWell(
//                 onTap: () {
//                   // Navigate using GetX when tapping anywhere on the search bar
//                   Get.to(
//                       SearchNotFoundScreen()); // Replace with your target page
//                 },
//                 borderRadius: BorderRadius.circular(30),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[100],
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.search, color: Colors.grey),
//                       horizontalSpace10,
//                       const Expanded(
//                         child: Text(
//                           "Search...",
//                           style: TextStyle(color: Colors.grey),
//                         ),
//                       ),
//                       const Padding(
//                         padding: EdgeInsets.all(8.0),
//                         child: Icon(Icons.close, color: Colors.grey),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               // 🔍 Search Field
//               // Container(
//               //   padding: const EdgeInsets.symmetric(horizontal: 12),
//               //   decoration: BoxDecoration(
//               //     color: Colors.grey[100],
//               //     borderRadius: BorderRadius.circular(30),
//               //   ),
//               //   child: Row(
//               //     children: [
//               //       const Icon(Icons.search, color: Colors.grey),
//               //       horizontalSpace10,
//               //       Expanded(
//               //         child: TextField(
//               //           decoration: const InputDecoration(
//               //             border: InputBorder.none,
//               //             hintText: "Search...",
//               //           ),
//               //         ),
//               //       ),
//               //       IconButton(
//               //         icon: const Icon(Icons.close, color: Colors.grey),
//               //         onPressed: () {
//               //           // clear logic
//               //         },
//               //       )
//               //     ],
//               //   ),
//               // ),

//               verticalSpace20,

//               // 🕘 Recent Searches
//               const Text("Recent Searches",
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               verticalSpace10,
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 8,
//                 children: recentSearches.map((e) => _buildChip(e)).toList(),
//               ),

//               verticalSpace20,

//               // 🍽 Popular Cuisines
//               const Text("Popular Cuisines",
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               verticalSpace10,
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 8,
//                 children: popularCuisines.map((e) => _buildChip(e)).toList(),
//               ),

//               verticalSpace20,

//               // 🌍 All Cuisines
//               const Text("All Cuisines",
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               verticalSpace10,
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 8,
//                 children: allCuisines.map((e) => _buildChip(e)).toList(),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildChip(String label) {
//     return OutlinedButton(
//       style: OutlinedButton.styleFrom(
//         foregroundColor: AppColors.primary,
//         side: const BorderSide(color: AppColors.primary),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       ),
//       onPressed: () {
//         // TODO: Handle chip tap
//       },
//       child: Text(label),
//     );
//   }
// }
