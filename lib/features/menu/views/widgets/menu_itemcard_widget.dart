import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/helpers/extentions.dart';
import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';
import 'package:vfoods/features/menu/menu_controller.dart';

import '../../../../core/common/widgets/confirmation_dialog.dart';
import '../../../../core/helpers/exports.dart';

class MenuItemCard extends GetView<AppMenuController> {
  const MenuItemCard(this.menuItem, {super.key});
  final MenuItem menuItem;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          img(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Price
                namePriceRow(),

                verticalSpace5,
                description(),

                // Status & Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    itemStatus(),
                    editDeleteButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container img() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          image: DecorationImage(
              image: NetworkImage(menuItem.imageUrls!.isEmpty
                  ? AppStrings.foodImageUrl
                  : '${AppConstants.baseUrl}/${menuItem.imageUrls?.first}'),
              fit: BoxFit.cover)),
    );
  }

  Container itemStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: menuItem.v.toString() == '0'
            ? Colors.green[100]
            : Colors.orange[100],
        borderRadius: BorderRadius.circular(5),
      ),
      child: const Text(AppStrings.available,
          style: TextStyle(color: Colors.black87)),
    );
  }

  Row editDeleteButton() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.edit, size: 18),
          onPressed: () {
            controller.selectedMenu(menuItem);
            controller.onEditMenuTap();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete, size: 18),
          onPressed: () {
            Get.dialog(
              ConfirmationDialog(
                onConfirm: () => controller.deleteMenu(menuItem),
                message: AppStrings.deleteConfirmMessage,
              ),
            );
          },
        ),
      ],
    );
  }

  Text description() {
    return Text(menuItem.description.toString(),
        maxLines: 2, overflow: TextOverflow.ellipsis);
  }

  Row namePriceRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(menuItem.name.toString(),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text("${AppConstants.currency}${menuItem.price?.toINRCurrency()}",
            style: const TextStyle(fontSize: 16, color: Colors.blue)),
      ],
    );
  }
}
