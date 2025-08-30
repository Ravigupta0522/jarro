import 'package:readmore/readmore.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/food_details/views/food_details_bottomsheet.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class RowFoodCard extends GetView<UserOrderController> {
  final MenuItem menuItem;
  const RowFoodCard({super.key, required this.menuItem});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openFoodDetails(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildTextColumn()),
            _buildImageWithButton(),
          ],
        ),
      ),
    );
  }

  /// Open bottom sheet on tap
  void _openFoodDetails(BuildContext context) {
    controller.menuDetails.value = menuItem;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FoodDetailBottomSheet(menuItem),
    );
  }

  /// --- Text Column (Name, desc, price, prep time)
  Widget _buildTextColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(menuItem.name?.capitalize ?? "", style: f16BoldBlack),
        verticalSpace5,
        _buildDescription(),
        verticalSpace5,
        _buildPrice(),
        verticalSpace10,
        _buildPrepTime(),
      ],
    );
  }

  /// Description with ReadMore
  Widget _buildDescription() {
    return ReadMoreText(
      menuItem.description ?? '',
      trimMode: TrimMode.Line,
      trimLines: 2,
      colorClickableText: AppColors.primary,
      trimCollapsedText: AppStrings.seemore,
      moreStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
      lessStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
      style: const TextStyle(
        fontSize: 13,
        color: Colors.black54,
      ),
    );
  }

  /// Price line (first variant)
  Widget _buildPrice() {
    if (menuItem.variants?.isEmpty ?? true) return const SizedBox();
    final first = menuItem.variants!.first;
    return Text(
      "₹ ${first.price?.toStringAsFixed(2)} (${first.label} ${first.quantityDesc})",
      style: f14BoldBlack,
    );
  }

  /// Preparation Time
  Widget _buildPrepTime() {
    if (menuItem.preparationTime == null) return const SizedBox();
    return Row(
      children: [
        const Icon(Icons.access_time, size: 16, color: AppColors.orange),
        horizontalSpace5,
        Text(
          "${menuItem.preparationTime} min",
          style: f14RegularGrey,
        ),
      ],
    );
  }

  /// --- Image + Add Button
  Widget _buildImageWithButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: menuItem.imageUrls?.isEmpty ?? true
              ? Image.asset(
                  Assets.icons.pizza.path,
                  width: 120,
                  height: 100,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  menuItem.imageUrls!.first,
                  width: 120,
                  height: 100,
                  fit: BoxFit.cover,
                ),
        ),
        Positioned(
          bottom: -15,
          right: 9,
          child: AddItemButtonWidget(menuItem: menuItem),
        ),
      ],
    );
  }
}

/// ------------------
/// Add / Counter Button
/// ------------------
class AddItemButtonWidget extends StatelessWidget {
  AddItemButtonWidget({super.key, required this.menuItem});
  final controller = Get.find<UserOrderController>();
  final MenuItem menuItem;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isQuantitySelected(menuItem).value) {
        return _buildAddButton();
      }
      return _buildCounter();
    });
  }

  /// Add button
  Widget _buildAddButton() {
    return SizedBox(
      width: 100,
      height: 40,
      child: PrimaryButton(
        backgroundColor: AppColors.green,
        onPressed: () => controller.onAddPressed(menuItem),
        text: AppStrings.add,
      ),
    );
  }

  /// Item counter
  Widget _buildCounter() {
    final cartItem =
        controller.menuCartList.firstWhere((item) => item.id == menuItem.id);
    return ItemCounterButton(
      quantity: cartItem.quantity,
      onIncrement: (quantity) =>
          controller.onQuantityChanged(quantity, menuItem.id!),
      onDecrement: (quantity) =>
          controller.onQuantityChanged(quantity, menuItem.id!),
    );
  }
}
