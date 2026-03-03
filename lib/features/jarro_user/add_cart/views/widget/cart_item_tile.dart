import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartItemTile extends StatelessWidget {
  final UserOrderController controller;
  final CartMenuItem menuItem;

  const CartItemTile({
    super.key,
    required this.controller,
    required this.menuItem,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = (menuItem.imageUrls?.isNotEmpty == true)
        ? menuItem.imageUrls!.first
        : null;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ItemImage(imageUrl: imageUrl),
            const SizedBox(width: 8),
            Expanded(
              child: _ItemDetails(controller: controller, menuItem: menuItem),
            ),
            const SizedBox(width: 8),
            _ItemCounter(controller: controller, menuItem: menuItem),
          ],
        ),
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  final String? imageUrl;
  const _ItemImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: imageUrl != null
          ? Image.network(imageUrl!, width: 55, height: 55, fit: BoxFit.cover)
          : Image.asset(Assets.icons.pizza.path,
              width: 55, height: 55, fit: BoxFit.cover),
    );
  }
}

class _ItemDetails extends StatelessWidget {
  final UserOrderController controller;
  final CartMenuItem menuItem;
  const _ItemDetails({required this.controller, required this.menuItem});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          menuItem.name?.capitalizeFirstLetter() ?? '',
          style: f14BoldBlack,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              "${AppStrings.rupeeSymbol}${menuItem.price.toStringAsFixed(2)}",
              style: f14BoldBlack.copyWith(color: AppColors.green),
            ),
            if (menuItem.variant != null)
              _VariantChip(controller: controller, menuItem: menuItem),
          ],
        ),
      ],
    );
  }
}

class _VariantChip extends StatelessWidget {
  final UserOrderController controller;
  final CartMenuItem menuItem;
  const _VariantChip({required this.controller, required this.menuItem});

  @override
  Widget build(BuildContext context) {
    final original =
        controller.menuList.firstWhereOrNull((item) => item.id == menuItem.id);
    final hasMultiple =
        original?.variants != null && original!.variants!.length > 1;
    final label =
        "${menuItem.variant!.label?.capitalizeFirstLetter()} / ${menuItem.variant!.quantityDesc?.capitalizeFirstLetter()}";

    if (hasMultiple) {
      return GestureDetector(
        onTap: () => controller.openVariantSheetForCartItem(menuItem),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.grey.withOpacity(0.08),
            borderRadius: BorderRadius.circular(4),
            border:
                Border.all(color: AppColors.grey.withOpacity(0.25), width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: f12RegularGrey.copyWith(fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(width: 3),
              Icon(Icons.edit_outlined,
                  size: 11, color: AppColors.grey.withOpacity(0.7)),
            ],
          ),
        ),
      );
    }

    return Text(label,
        style: f12RegularGrey, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}

class _ItemCounter extends StatelessWidget {
  final UserOrderController controller;
  final CartMenuItem menuItem;
  const _ItemCounter({required this.controller, required this.menuItem});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 65,
          height: 32,
          child: ItemCounterButton(
            quantity: menuItem.quantity,
            onIncrement: (qty) {
              menuItem.quantity = qty;
              controller.menuCartList.refresh();
            },
            onDecrement: (qty) {
              if (qty == 0) {
                controller.menuCartList.remove(menuItem);
              } else {
                menuItem.quantity = qty;
                controller.menuCartList.refresh();
              }
            },
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "${AppStrings.total}: ${AppStrings.rupeeSymbol}${(menuItem.price * menuItem.quantity).toStringAsFixed(2)}",
          style: f12BoldBlack,
        ),
      ],
    );
  }
}
