import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/food_details/views/food_details_widgets.dart';
import 'package:vfoods/features/jarro/user_order_controller.dart';

class RowFoodCard extends GetView<UserOrderController> {
  final String? id;
  final String image;
  final String title;
  final String? price;
  final String? rating;
  final String? description;
  final String? preparationTime;
  final String? reviews;
  final bool? isFavorite;
  final bool? isPromo;

  const RowFoodCard({
    super.key,
    required this.image,
    required this.title,
    this.description,
    this.preparationTime,
    this.price,
    this.rating,
    this.reviews,
    this.isFavorite,
    this.id,
    this.isPromo = false,
  });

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
                      const Text(
                        "🟩 ",
                        style: TextStyle(fontSize: 10),
                      ),
                      verticalSpace5,
                      Text(title, style: f16BoldBlack),
                      verticalSpace10,
                      Text(price!, style: f14BoldBlack),
                      verticalSpace5,
                      Text("🕒 $preparationTime", style: f12RegularGrey),
                      verticalSpace10,
                      if (description != null)
                        ExpandableTextWidget(
                          text: description!,
                          trimLines: 2,
                        ),
                    ],
                  ),
                ),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    image,
                    width: 130,
                    height: 130,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 125,
            left: 260,
            child: Obx(() {
              int quantity = controller.getQuantity(title);
              if (quantity == 0) {
                return SizedBox(
                  width: 70,
                  height: 40,
                  child: PrimaryButton(
                    onPressed: () => controller.incrementQuantity(title),
                    text: AppStrings.add,
                  ),
                );
              } else {
                return ItemCounterButton(
                  quantity: quantity,
                  onIncrement: () => controller.incrementQuantity(title),
                  onDecrement: () => controller.decrementQuantity(title),
                );
              }
            }),
          )
        ],
      ),
    );
  }
}

/// Expandable Text Widget
class ExpandableTextWidget extends StatefulWidget {
  final String text;
  final int trimLines;

  const ExpandableTextWidget({
    super.key,
    required this.text,
    this.trimLines = 2,
  });

  @override
  State<ExpandableTextWidget> createState() => _ExpandableTextWidgetState();
}

class _ExpandableTextWidgetState extends State<ExpandableTextWidget> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) {
        final span = TextSpan(text: widget.text);
        final tp = TextPainter(
          text: span,
          maxLines: widget.trimLines,
          textDirection: TextDirection.ltr,
        );
        tp.layout(maxWidth: size.maxWidth);
        final isOverflow = tp.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.text,
                maxLines: isExpanded ? null : widget.trimLines,
                overflow:
                    isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: f14RegularGrey),
            if (isOverflow)
              GestureDetector(
                onTap: () => setState(() => isExpanded = !isExpanded),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    isExpanded ? "See Less" : "See More",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
