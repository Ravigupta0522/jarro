import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/food_details/views/food_details_bottomsheet.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/add_item_button.dart';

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
        decoration: _boxDecoration(),
        child: Row(
          children: [
            _foodImage(),
            Expanded(child: _foodDetails()),
          ],
        ),
      ),
    );
  }

  /// ---------- Food Detail BottomSheet ----------
  void _openFoodDetails(BuildContext context) {
    controller.menuDetails.value = menuItem;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FoodDetailBottomSheet(menuItem),
    );
  }

  /// ---------- Card Decoration ----------
  BoxDecoration _boxDecoration() {
    return BoxDecoration(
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
    );
  }

  /// ---------- Left: Food Image ----------
  Widget _foodImage() {
    final imageWidget = (menuItem.imageUrls?.isEmpty ?? true)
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
          );

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        bottomLeft: Radius.circular(20),
      ),
      child: Stack(
        children: [
          imageWidget,
          _imageGradientOverlay(),
        ],
      ),
    );
  }

  /// ---------- Gradient Overlay on Image ----------
  Widget _imageGradientOverlay() {
    return Positioned(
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
    );
  }

  /// ---------- Right: Food Details ----------
  Widget _foodDetails() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _foodTitle(),
          const SizedBox(height: 4),
          _foodDescription(),
          verticalSpace12,
          _foodPrice(),
          verticalSpace5,
          _timeAndButtonRow(),
        ],
      ),
    );
  }

  /// ---------- Food Title ----------
  Widget _foodTitle() {
    return Text(
      menuItem.name?.capitalizeFirstLetter() ?? "",
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }

  /// ---------- Food Description ----------
  Widget _foodDescription() {
    return Text(
      menuItem.description ?? "",
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 13,
        color: Colors.black54,
        height: 1.4,
      ),
    );
  }

  /// ---------- Price ----------
  Widget _foodPrice() {
    final firstVariant =
        menuItem.variants?.isNotEmpty == true ? menuItem.variants!.first : null;

    if (firstVariant == null) return const SizedBox();

    return Row(
      children: [
        Text(
          "₹ ${firstVariant.price?.toStringAsFixed(2)}",
          style: f14BoldBlack,
        ),
        horizontalSpace5,
        Text(
          "(${firstVariant.label?.capitalizeFirstLetter() ?? ''})",
          style: f12BoldGrey,
        ),
      ],
    );
  }

  /// ---------- Time + Add Button ----------
  Widget _timeAndButtonRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _preparationTimeBadge(),
        AddItemButtonWidget(menuItem: menuItem),
      ],
    );
  }

  /// ---------- Preparation Time Badge ----------
  Widget _preparationTimeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.access_time, size: 13, color: AppColors.orange),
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
    );
  }
}
