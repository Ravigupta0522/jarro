import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro/food_details/views/food_details_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class RowFoodCard extends GetView<UserOrderController> {
  final MenuItem menuItem;
  final Function(int)? onQuantityChanged;

  const RowFoodCard(
      {super.key, required this.menuItem, this.onQuantityChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const FoodDetailBottomSheet(),
        );
      },
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const Text(
                      //   "🟩 ",
                      //   style: TextStyle(fontSize: 10),
                      // ),
                      verticalSpace5,
                      Text(menuItem.name!, style: f16BoldBlack),
                      verticalSpace10,
                      Text(menuItem.price!.toStringAsFixed(2),
                          style: f14BoldBlack),
                      verticalSpace5,
                      Text("🕒 ${menuItem.preparationTime}",
                          style: f12RegularGrey),
                      verticalSpace10,
                      // if (menuItem.description != null).  todo use readore
                      //   ExpandableTextWidget(
                      //     text: menuItem.description!,
                      //     trimLines: 2,
                      //   ),
                    ],
                  ),
                ),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: menuItem.imageUrls!.isEmpty
                      ? Image.asset(
                          Assets.icons.pizza.path,
                          width: 130,
                          height: 130,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          menuItem.imageUrls!.first,
                          width: 130,
                          height: 130,
                          fit: BoxFit.cover,
                        ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 10,
            right: 30,
            child: Obx(() {
              if (!controller.menuCartList.contains(menuItem)) {
                return SizedBox(
                  width: 70,
                  height: 40,
                  child: PrimaryButton(
                    onPressed: () {
                      menuItem.quantity = 1; // Set initial quantity to 1
                      controller.menuCartList.add(menuItem);
                    },
                    text: AppStrings.add,
                  ),
                );
              }
              return ItemCounterButton(
                quantity: menuItem.quantity,
                onIncrement: (quantity) {
                  onQuantityChanged?.call(quantity);
                },
                onDecrement: (quantity) {
                  onQuantityChanged?.call(quantity);
                },
              );
            }),
          )
        ],
      ),
    );
  }
}

// /// Expandable Text Widget
// class ExpandableTextWidget extends StatefulWidget {
//   final String text;
//   final int trimLines;

//   const ExpandableTextWidget({
//     super.key,
//     required this.text,
//     this.trimLines = 2,
//   });

//   @override
//   State<ExpandableTextWidget> createState() => _ExpandableTextWidgetState();
// }

// class _ExpandableTextWidgetState extends State<ExpandableTextWidget> {
//   bool isExpanded = false;

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, size) {
//         final span = TextSpan(text: widget.text);
//         final tp = TextPainter(
//           text: span,
//           maxLines: widget.trimLines,
//           textDirection: TextDirection.ltr,
//         );
//         tp.layout(maxWidth: size.maxWidth);
//         final isOverflow = tp.didExceedMaxLines;

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(widget.text,
//                 maxLines: isExpanded ? null : widget.trimLines,
//                 overflow:
//                     isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
//                 style: f14RegularGrey),
//             if (isOverflow)
//               GestureDetector(
//                 onTap: () => setState(() => isExpanded = !isExpanded),
//                 child: Padding(
//                   padding: const EdgeInsets.only(top: 2),
//                   child: Text(
//                     isExpanded ? "See Less" : "See More",
//                     style: const TextStyle(
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
// }
