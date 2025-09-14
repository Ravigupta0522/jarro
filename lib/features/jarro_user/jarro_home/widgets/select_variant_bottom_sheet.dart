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
            // Item image, title, and close button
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
                GestureDetector(
                  onTap: () => Get.back(),
                  child: const Icon(Icons.close, size: 24),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Section header
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Quantity', style: f16BoldBlack),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Select any 1', style: f13RegularGrey),
            ),

            verticalSpace15,

            // Variant options
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Obx(() {
                controller.updateUI.value;

                final selectedCartItem = controller.menuCartList.firstWhere(
                  (item) => item.id == menuItem.id,
                );

                return Column(
                  children: menuItem.variants!.map((variant) {
                    final isSelected = selectedCartItem.variant == variant;

                    return GestureDetector(
                      onTap: () {
                        _onVariantSelected(selectedCartItem, variant);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.green.withOpacity(0.08)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                variant.label ?? '',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              "₹${variant.price!.toStringAsFixed(0)}",
                              style: const TextStyle(fontSize: 15),
                            ),
                            const SizedBox(width: 8),
                            // Radio button on the right
                            Radio<MenuVariants>(
                              value: variant,
                              groupValue: selectedCartItem.variant,
                              activeColor: Colors.green,
                              onChanged: (value) {
                                if (value != null) {
                                  _onVariantSelected(selectedCartItem, value);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ),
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
    Get.close(1);
  }
}
