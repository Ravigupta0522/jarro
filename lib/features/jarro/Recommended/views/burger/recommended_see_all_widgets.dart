// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:vfoods/features/jarro/Recommended/views/burger/hamburger_widgets.dart';
// import 'package:vfoods/features/jarro/Recommended/views/pizza/pizza_widget.dart';
// import 'package:vfoods/features/jarro/jarro_home/widgets/common_food_card.dart';

// import '../../../../../core/common/widgets/buttons.dart';
// import '../../../../../core/common/widgets/scaffold.dart';
// import '../../../../../core/common/widgets/sizebox.dart';
// import '../../../../../core/helpers/app_strings.dart';
// import '../../../../../gen/assets.gen.dart';

// class RecommendedSeeAllScreen extends StatelessWidget {
//   const RecommendedSeeAllScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return AppScaffold(
//       isUserApp: true,
//       appBar: AppBar(
//         title: const Text("Recommended For You 😍"),
//         leading: const BackButton(),
//         actions: const [
//           Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(15),
//         child: Column(
//           children: [
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   SizedBox(
//                       width: 60,
//                       height: 40,
//                       child: PrimaryButton(
//                         onPressed: () {},
//                         text: AppStrings.all,
//                       )),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 100,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {
//                             Get.to(HamburgerScreen());
//                           },
//                           text: AppStrings.hamburger)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 70,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {
//                             Get.to(PizzaScreen());
//                           },
//                           text: AppStrings.pizza)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 100,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.hamburger)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 70,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.pizza)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 100,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.hamburger)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 70,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.pizza)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 100,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.hamburger)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 70,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.pizza)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 100,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.hamburger)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 70,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.pizza)),
//                   horizontalSpace10,
//                   SizedBox(
//                       width: 100,
//                       height: 40,
//                       child: PrimaryButton(
//                           onPressed: () {}, text: AppStrings.hamburger)),
//                 ],
//               ),
//             ),
//             verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//             //verticalSpace10,
//             RowFoodCard(
//               image: Assets.icons.pizza.path,
//               title: 'Vegetarian Noodles',
//               rating: '4.9',
//               reviews: '(2.3k)',
//               price: '\$2.00',
//               isFavorite: true,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
