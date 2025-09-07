import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/common_food_card.dart';

class FoodDetailBottomSheet extends GetView<UserOrderController> {
  final MenuItem menuItem;
  const FoodDetailBottomSheet(this.menuItem, {super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFoodImage(size),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(), // 👈 Name + Add btn
                    const Divider(thickness: 1, color: Colors.black12),
                    _buildVariants(), // 👈 Variants list
                    _buildDescription(), // 👈 Description
                    _buildPreparationTime() // 👈 Prep time
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// --- Food Image with Close Button ---
  Widget _buildFoodImage(Size size) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: (menuItem.imageUrls == null || menuItem.imageUrls!.isEmpty)
              ? Image.asset(
                  Assets.icons.burger.path,
                  width: double.infinity,
                  height: size.height * 0.35,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  menuItem.imageUrls!.first,
                  width: double.infinity,
                  height: size.height * 0.35,
                  fit: BoxFit.cover,
                ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: CircleAvatar(
            backgroundColor: Colors.black45,
            child: IconButton(
              icon: const Icon(Icons.close, color: AppColors.white),
              onPressed: () => Get.back(),
            ),
          ),
        ),
      ],
    );
  }

  /// --- Header: Name + Add Button ---
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            menuItem.name ?? '',
            style: f20BoldBlack,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AddItemButtonWidget(menuItem: menuItem),
      ],
    );
  }

  /// --- Variants ---
  Widget _buildVariants() {
    if (menuItem.variants?.isEmpty ?? true) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        verticalSpace10,
        const Text("Available Options", style: f16RegularBlack),
        verticalSpace5,
        Column(
          children: menuItem.variants!.map((variant) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: AppColors.grey400, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "${variant.label} ${variant.quantityDesc}",
                      style: f14BoldBlack.copyWith(
                        color: AppColors.black54,
                      ),
                    ),
                  ),
                  Text(
                    "₹ ${variant.price?.toStringAsFixed(2) ?? '0.00'}",
                    style: f14BoldBlack.copyWith(color: AppColors.black54),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// --- Description ---
  Widget _buildDescription() {
    if ((menuItem.description ?? '').isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        verticalSpace15,
        const Text("Description", style: f16RegularBlack),
        verticalSpace5,
        Text(
          menuItem.description!,
          style: const TextStyle(
            color: Colors.black54,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  /// --- Preparation Time ---
  Widget _buildPreparationTime() {
    if (menuItem.preparationTime == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Row(
        children: [
          const Icon(Icons.timer, size: 18, color: Colors.orange),
          const SizedBox(width: 6),
          Text(
            "Preparation Time: ${menuItem.preparationTime} min",
            style: f14BoldBlack.copyWith(color: Colors.orange),
          ),
        ],
      ),
    );
  }
}
