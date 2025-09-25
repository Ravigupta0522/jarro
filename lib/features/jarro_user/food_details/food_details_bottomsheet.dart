import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/add_item_button.dart';

class FoodDetailBottomSheet extends GetView<UserOrderController> {
  final MenuItem menuItem;
  const FoodDetailBottomSheet(this.menuItem, {super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFoodImage(size),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _divider(),
                    _buildPreparationTime(),
                    verticalSpace10,
                    _buildVariants(),
                    _buildDescription(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Divider _divider() => const Divider(thickness: 1, color: Colors.black12);

  /// --- Top Image with Close Button ---
  Widget _buildFoodImage(Size size) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: (menuItem.imageUrls == null || menuItem.imageUrls!.isEmpty)
              ? Image.asset(
                  Assets.icons.burger.path,
                  width: double.infinity,
                  height: size.height * 0.3,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  menuItem.imageUrls!.first,
                  width: double.infinity,
                  height: size.height * 0.3,
                  fit: BoxFit.cover,
                ),
        ),
        Positioned(
          top: 14,
          left: 14,
          child: CircleAvatar(
            backgroundColor: Colors.black54,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Get.back(),
            ),
          ),
        ),
      ],
    );
  }

  /// --- Header: Name + Add/Counter ---
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(menuItem.name ?? '', style: f22SemiboldBlack),
        ),
        AddItemButtonWidget(menuItem: menuItem),
      ],
    );
  }

  /// --- Variants ---
  Widget _buildVariants() {
    if (menuItem.variants?.isEmpty ?? true) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Variants', style: f14BoldBlack),
          verticalSpace5,
          ...menuItem.variants!.map((variant) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(variant.label ?? '', style: f14RegularBlack),
                    ),
                    Text(
                      "₹${variant.price?.toStringAsFixed(0) ?? '0'}",
                      style: f14BoldBlack,
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  /// --- Description ---
  Widget _buildDescription() {
    if ((menuItem.description ?? '').isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpace5,
          Text(menuItem.description!, style: f14RegularGrey),
        ],
      ),
    );
  }

  /// --- Preparation Time ---
  Widget _buildPreparationTime() {
    if (menuItem.preparationTime == null) return const SizedBox();
    return Row(
      children: [
        const Icon(Icons.timer, size: 18, color: Colors.orange),
        horizontalSpace4,
        Text(
          "${menuItem.preparationTime} min",
          style: f14BoldBlack.copyWith(color: Colors.orange),
        ),
      ],
    );
  }
}
