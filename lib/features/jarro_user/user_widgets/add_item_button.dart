import '../../../core/common/widgets/item_counter_button.dart';
import '../../../core/helpers/exports.dart';
import '../../../core/models/response_model/menu/common_menu_res.dart';
import '../jarro_home/controller/user_order_controller.dart';

class AddItemButtonWidget extends StatelessWidget {
  AddItemButtonWidget({
    super.key,
    required this.menuItem,
    this.width,
    this.height,
    this.textStyle,
  });
  final controller = Get.find<UserOrderController>();
  final MenuItem menuItem;
  final double? width;
  final double? height;
  final TextStyle? textStyle;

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
      width: width ?? 100,
      height: height ?? 40,
      child: PrimaryButton(
        backgroundColor: AppColors.green,
        onPressed: () => controller.onAddPressed(menuItem),
        text: AppStrings.add,
        buttonTextStyle: textStyle,
        borderRadius: 4,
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
      width: width,
      height: height,
      textStyle: textStyle,
    );
  }
}
