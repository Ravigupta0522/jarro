import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MenuCardAddButton extends StatelessWidget {
  final MenuItem item;
  final ManualBillController controller;
  final int qty;
  final MenuVariants? selectedVariant;

  const MenuCardAddButton({
    super.key,
    required this.item,
    required this.controller,
    required this.qty,
    this.selectedVariant,
  });

  @override
  Widget build(BuildContext context) {
    if (qty > 0) {
      return Center(
        child: SizedBox(
          height: 32,
          child: ItemCounterButton(
            quantity: qty,
            onIncrement: (_) =>
                controller.addItem(item, variant: selectedVariant),
            onDecrement: (_) => controller.decreaseItem(item),
          ),
        ),
      );
    }
    return _buildAddButton(item);
  }

  Widget _buildAddButton(MenuItem item) {
    return GestureDetector(
      onTap: () => controller.addItem(item, variant: selectedVariant),
      child: _buildAddButtonContainer(),
    );
  }

  Widget _buildAddButtonContainer() {
    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 35,
          transform: isHovered
              ? (Matrix4.identity()..scale(1.05))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            color: isHovered ? AppColors.primary : AppColors.primary,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: const Center(
            child: Text(
              AppStrings.add,
              style: f14BoldWhite,
            ),
          ),
        );
      },
    );
  }
}
