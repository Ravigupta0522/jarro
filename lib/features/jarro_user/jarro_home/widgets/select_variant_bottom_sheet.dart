import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class SelectItemVariantBottomSheetWidget extends StatelessWidget {
  SelectItemVariantBottomSheetWidget({
    super.key,
    required this.menuItem,
  });
  final controller = Get.find<UserOrderController>();
  final MenuItem menuItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Obx(() {
            controller.updateUI.value;
            return ListView.builder(
                itemCount: menuItem.variants!.length,
                itemBuilder: (bc, i) {
                  var item = menuItem.variants![i];

                  return ListTile(
                    title: Text(item.label!),
                    subtitle: Text("₹ ${item.price!.toStringAsFixed(2)}"),
                    trailing: Radio<MenuVariants>(
                      value: item,
                      groupValue: controller.menuCartList
                          .firstWhere((cartItem) => cartItem.id == menuItem.id)
                          .variant,
                      onChanged: (value) {
                        if (value == null) return;
                        controller.menuCartList
                            .firstWhere(
                                (cartItem) => cartItem.id == menuItem.id)
                            .variant = value;
                        controller.menuCartList
                            .firstWhere(
                                (cartItem) => cartItem.id == menuItem.id)
                            .price = value.price!;
                        controller.menuCartList.refresh();
                        controller.updateUI.toggle();
                        Get.back();
                      },
                    ),
                  );
                });
          }),
        )
      ],
    );
  }
}
