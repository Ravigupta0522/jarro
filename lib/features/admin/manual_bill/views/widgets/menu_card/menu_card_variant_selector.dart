import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MenuCardVariantSelector extends StatelessWidget {
  final MenuItem item;
  final ManualBillController controller;
  final MenuVariants? selectedVariant;
  final int price;

  const MenuCardVariantSelector({
    super.key,
    required this.item,
    required this.controller,
    required this.selectedVariant,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    if (item.variants == null || item.variants!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Helpers.isDesktop
        ? PopupMenuButton<MenuVariants>(
            constraints: const BoxConstraints(minWidth: 220),
            padding: EdgeInsets.zero,
            elevation: 3,
            shadowColor: Colors.black12,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.grey.withOpacity(0.5)),
            ),
            tooltip: AppStrings.selectVariant.tr,
            initialValue: selectedVariant,
            offset: const Offset(0, 4),
            onSelected: (variant) {
              controller.setActiveVariant(item, variant);
            },
            itemBuilder: (context) {
              return item.variants!.map((variant) {
                final isSelected = selectedVariant?.label == variant.label;
                return PopupMenuItem<MenuVariants>(
                  value: variant,
                  height: 48,
                  padding: EdgeInsets.zero,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? AppColors.primary : Colors.transparent,
                      border: item.variants!.last == variant
                          ? null
                          : Border(
                              bottom: BorderSide(
                                  color: AppColors.grey.withOpacity(0.1))),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                variant.label?.capitalizeFirstLetter() ??
                                    AppStrings.empty.tr,
                                style:
                                    isSelected ? f14BoldWhite : f14RegularBlack,
                              ),
                              if (variant.quantityDesc != null)
                                Text(
                                  variant.quantityDesc!,
                                  style: isSelected
                                      ? f12RegularWhite
                                      : f12RegularGrey.copyWith(fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              "₹${variant.price?.toInt() ?? 0}",
                              style: isSelected ? f14BoldWhite : f14BoldBlack,
                            ),
                            if (isSelected) ...[
                              horizontalSpace12,
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ]
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList();
            },
            child: _buildVariantChip(price, selectedVariant, item),
          )
        : GestureDetector(
            onTap: () => controller.showVariantSelection(item, selectedVariant),
            child: _buildVariantChip(price, selectedVariant, item),
          );
  }

  Widget _buildVariantChip(
      int price, MenuVariants? selectedVariant, MenuItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "₹$price",
            style: f12BoldPrimary,
          ),
          const Text(" • ", style: f12RegularGrey),
          Flexible(
            child: Text(
              selectedVariant?.label!.capitalizeFirstLetter() ??
                  AppStrings.empty.tr,
              style: f12RegularBlack.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          horizontalSpace4,
          if (item.variants!.length > 1)
            Icon(
              Helpers.isDesktop
                  ? Icons.keyboard_arrow_down_rounded
                  : Icons.arrow_drop_down,
              size: 16,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }
}
