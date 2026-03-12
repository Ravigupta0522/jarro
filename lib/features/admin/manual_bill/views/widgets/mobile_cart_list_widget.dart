import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MobileCartListWidget extends GetView<ManualBillController> {
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const MobileCartListWidget({
    super.key,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return ListView.separated(
        shrinkWrap: shrinkWrap,
        physics: physics,
        padding: const EdgeInsets.all(16),
        itemCount: controller.cart.length,
        separatorBuilder: (_, __) => const Divider(height: 24),
        itemBuilder: (_, index) {
          final item = controller.cart[index];
          final qty = item.quantity;
          final price = item.price.toInt();

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrls?.isNotEmpty == true
                      ? item.imageUrls!.first
                      : AppStrings.foodImageUrl.tr,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.image_not_supported,
                          size: 24, color: Colors.grey),
                    );
                  },
                ),
              ),
              horizontalSpace10,

              // Item Details (Flexible)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name ?? AppStrings.empty.tr,
                      style: f14BoldBlack,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    verticalSpace4,

                    // Variant and Price Row
                    Row(
                      children: [
                        Text("x$qty", style: f12RegularGrey),
                        horizontalSpace8,
                        Text("₹$price", style: f12BoldPrimary),
                        horizontalSpace8,

                        // Variant Chip (if exists)
                        if (item.variant != null)
                          Builder(builder: (context) {
                            final menuItem = controller.menuList
                                .firstWhereOrNull((m) => m.id == item.id);
                            final hasMultiple =
                                (menuItem?.variants?.length ?? 0) > 1;

                            if (!hasMultiple) {
                              // Static display if no other variants
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  item.variant!.label!.capitalizeFirstLetter(),
                                  style: f12RegularGrey.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            }

                            return GestureDetector(
                              onTap: () {
                                if (menuItem != null) {
                                  controller.showVariantSelection(
                                      menuItem, item.variant);
                                }
                              },
                              child: HoverWidget(
                                builder: (isHovered) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isHovered
                                          ? AppColors.primary.withOpacity(0.15)
                                          : AppColors.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isHovered
                                            ? AppColors.primary.withOpacity(0.5)
                                            : AppColors.primary
                                                .withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item.variant!.label!
                                              .capitalizeFirstLetter(),
                                          style: f12RegularGrey.copyWith(
                                            color: AppColors.primary,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        horizontalSpace4,
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 14,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
                      ],
                    ),
                  ],
                ),
              ),

              horizontalSpace10,

              // Counter Button (Right Side)
              Column(
                children: [
                  SizedBox(
                    height: 32,
                    width: 85,
                    child: ItemCounterButton(
                      quantity: qty,
                      onIncrement: (newQty) {
                        controller.addItem(
                          MenuItem(
                            id: item.id,
                            name: item.name,
                            imageUrls: item.imageUrls,
                            variants:
                                item.variant != null ? [item.variant!] : null,
                          ),
                        );
                      },
                      onDecrement: (newQty) {
                        controller.decreaseItem(
                          MenuItem(
                            id: item.id,
                            name: item.name,
                            imageUrls: item.imageUrls,
                            variants:
                                item.variant != null ? [item.variant!] : null,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    });
  }
}
