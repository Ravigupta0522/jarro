// import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';
// import '../../../../core/helpers/exports.dart';

// class MyCartScreen extends GetView<UserOrderController> {
//   const MyCartScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return AppScaffold(
//       isUserApp: true,
//       appBar: AppBar(
//         title: const Text("My Cart"),
//         leading: const BackButton(),
//         actions: const [
//           Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
//         ],
//       ),
//       body: ListView(
//         children: const [
//           CartItemCard(
//             image: 'assets/icons/pizza.jpg',
//             title: 'Mixed Salad Bon...',
//             price: '180.00',
//           ),
//           CartItemCard(
//             image: 'assets/icons/pizza.jpg',
//             title: 'Mixed Salad Bon...',
//             price: '180.00',
//           ),
//           CartItemCard(
//             image: 'assets/icons/pizza.jpg',
//             title: 'Mixed Salad Bon...',
//             price: '180.00',
//           ),
//           CartItemCard(
//             image: 'assets/icons/pizza.jpg',
//             title: 'Mixed Salad Bon...',
//             price: '180.00',
//           ),
//           CartItemCard(
//             image: 'assets/icons/pizza.jpg',
//             title: 'Mixed Salad Bon...',
//             price: '180.00',
//           ),
//         ],
//       ),
//     );
//   }
// }

// class CartItemCard extends StatefulWidget {
//   final String image;
//   final String title;
//   final String price;
//   final VoidCallback? onDelete;

//   const CartItemCard({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.price,
//     this.onDelete,
//   });

//   @override
//   State<CartItemCard> createState() => _CartItemCardState();
// }

// class _CartItemCardState extends State<CartItemCard> {
//   int quantity = 1;

//   void increment() {
//     setState(() => quantity++);
//   }

//   void decrement() {
//     if (quantity > 1) {
//       setState(() => quantity--);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(children: [
//       Container(
//         // margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         margin: EdgeInsets.all(5),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.white,
//           borderRadius: BorderRadius.circular(15),
//           // boxShadow: [
//           //   // BoxShadow(
//           //   //   color: Colors.black.withOpacity(0.05),
//           //   //   blurRadius: 6,
//           //   //   offset: const Offset(0, 3),
//           //   // )
//           // ],
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     widget.title,
//                     style: f16SemiBoldGrey,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   verticalSpace5,
//                   Text(
//                     "$quantity items",
//                     style: f14RegularGrey,
//                   ),
//                 ],
//               ),
//             ),
//             ClipRRect(
//               borderRadius: BorderRadius.circular(16),
//               child: Image.asset(
//                 widget.image,
//                 width: 100,
//                 height: 100,
//                 fit: BoxFit.cover,
//               ),
//             ),
//             horizontalSpace15,
//           ],
//         ),
//       ),
//       Positioned(
//         top: 100,
//         left: 270,
//         child: ItemCounterButton(
//           quantity: quantity,
//           onIncrement: increment,
//           onDecrement: decrement,
//         ),
//       ),
//     ]);
//   }
// }
