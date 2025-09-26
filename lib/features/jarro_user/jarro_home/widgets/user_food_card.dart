import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/food_details/views/food_details_bottomsheet.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/add_item_button.dart';

class UserFoodCard extends GetView<UserOrderController> {
  final MenuItem menuItem;
  final GlobalKey imageKey = GlobalKey();
  UserFoodCard({super.key, required this.menuItem});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openFoodDetails(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.grey.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [
            _buildImage(),
            Expanded(child: _buildDetails()),
          ],
        ),
      ),
    );
  }

  void _openFoodDetails(BuildContext context) {
    controller.menuDetails.value = menuItem;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FoodDetailBottomSheet(menuItem),
    );
  }

  /// ---------- Left Image ----------
  Widget _buildImage() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        bottomLeft: Radius.circular(20),
      ),
      child: Stack(
        children: [
          menuItem.imageUrls?.isEmpty ?? true
              ? Image.asset(
                  Assets.icons.pizza.path,
                  width: 130,
                  height: 150,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  key: imageKey,
                  menuItem.imageUrls!.first,
                  width: 130,
                  height: 150,
                  fit: BoxFit.cover,
                ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.35), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- Right Details ----------
  Widget _buildDetails() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            menuItem.name?.capitalize ?? "",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            menuItem.description ?? "",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
          verticalSpace12,
          _buildPrice(),
          verticalSpace5,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time,
                        size: 13, color: AppColors.orange),
                    const SizedBox(width: 4),
                    Text(
                      "${menuItem.preparationTime} min",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              AddItemButtonWidget(menuItem: menuItem),
            ],
          ),
        ],
      ),
    );
  }

  /// ---------- Price ----------
  Widget _buildPrice() {
    final first =
        menuItem.variants?.isNotEmpty == true ? menuItem.variants!.first : null;

    return Row(
      children: [
        if (first != null)
          Text(
            "₹ ${first.price?.toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.black87,
            ),
          ),
      ],
    );
  }
}
