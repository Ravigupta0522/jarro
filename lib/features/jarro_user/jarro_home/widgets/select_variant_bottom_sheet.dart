import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class SelectItemVariantBottomSheetWidget extends StatelessWidget {
  final MenuItem menuItem;
  final controller = Get.find<UserOrderController>();

  SelectItemVariantBottomSheetWidget({
    super.key,
    required this.menuItem,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight * 0.5,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top drag indicator
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Item image and title
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    menuItem.imageUrls?.isEmpty ?? true
                        ? Assets.icons.pizza.path
                        : menuItem.imageUrls!.first,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    menuItem.name ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Section header
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Size',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Required • Select any 1 option',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Variant options
            Obx(() {
              controller.updateUI.value; // triggers UI update

              final selectedCartItem = controller.menuCartList.firstWhere(
                (item) => item.id == menuItem.id,
              );

              return Column(
                children: menuItem.variants!.map((variant) {
                  final isSelected = selectedCartItem.variant == variant;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: isSelected
                        ? Colors.green.withOpacity(0.08)
                        : Colors.transparent,
                    leading: Radio<MenuVariants>(
                      value: variant,
                      groupValue: selectedCartItem.variant,
                      activeColor: Colors.green,
                      onChanged: (value) {
                        if (value != null) {
                          _onVariantSelected(selectedCartItem, value);
                        }
                      },
                    ),
                    title: Text(
                      variant.label ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Text(
                      "₹${variant.price!.toStringAsFixed(0)}",
                      style: const TextStyle(fontSize: 15),
                    ),
                    onTap: () => _onVariantSelected(selectedCartItem, variant),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _onVariantSelected(menuItem, MenuVariants variant) {
    menuItem.variant = variant;
    menuItem.price = variant.price!;
    controller.menuCartList.refresh();
    controller.updateUI.toggle();
    Get.back();
  }
}
