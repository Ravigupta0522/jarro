import 'package:readmore/readmore.dart';
import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/menu/menu_controller.dart';

import '../../../../core/common/widgets/confirmation_dialog.dart';
import '../../../../core/helpers/exports.dart';

class MenuItemCard extends GetView<AppMenuController> {
  const MenuItemCard(this.menuItem, {super.key});
  final MenuItem menuItem;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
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
                namePriceRow(),
                verticalSpace5,
                description(),
                verticalSpace10,
                Row(
                  children: [
                    Icon(Icons.timer, size: 14, color: Colors.grey[600]),
                    horizontalSpace5,
                    Text(
                      "${menuItem.preparationTime} min",
                      style: f14RegularGrey,
                    ),
                  ],
                ),
                verticalSpace5,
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

  Row itemStatus() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: menuItem.v.toString() == '0'
                ? Colors.green[100]
                : Colors.orange[100],
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text(
            AppStrings.available,
            style: f14RegularBlack,
          ),
        ),
      ],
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

  Widget description() {
    return ReadMoreText(
      menuItem.description.toString(),
      trimLines: 2,
      colorClickableText: AppColors.primary,
      trimMode: TrimMode.Line,
      trimCollapsedText: AppStrings.seemore,
      trimExpandedText: AppStrings.showLess,
      style: f14RegularGrey,
      moreStyle: f14RegularGrey,
      lessStyle: f14RegularGrey,
    );
  }

  Row namePriceRow() {
    return Row(
      children: [
        Expanded(
          child: ExpandableNameText(
              text: menuItem.name.toString(), style: f16BoldBlack),
        ),
        horizontalSpace10,
        TextButton(
          onPressed: () {
            Get.dialog(
              FractionallySizedBox(
                widthFactor: 0.5,
                child: AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: Text(menuItem.name ?? '', style: f16BoldPrimary),
                  content: SingleChildScrollView(
                    child: Column(
                      children: controller.menuList
                          .where((item) =>
                              item.variants != null &&
                              item.variants!.isNotEmpty)
                          .map((menuItem) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Table header
                            Container(
                              color: Colors.grey.shade200,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 4),
                              child: const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: Text("Label",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold))),
                                  Expanded(
                                      flex: 3,
                                      child: Text("Quantity",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold))),
                                  Expanded(
                                      flex: 2,
                                      child: Text("Price",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold))),
                                ],
                              ),
                            ),
                            const Divider(height: 1, thickness: 1),
                            // Table rows
                            ...menuItem.variants!.map((variant) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                        flex: 3,
                                        child: Text(
                                          variant.label.toString(),
                                          style: f14RegularGrey,
                                        )),
                                    Expanded(
                                        flex: 3,
                                        child: Text(
                                          variant.quantityDesc.toString(),
                                          style: f14RegularGrey,
                                        )),
                                    Expanded(
                                        flex: 2,
                                        child: Text(
                                          variant.price?.toINRCurrency() ?? "-",
                                          style: f14RegularGrey,
                                        )),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 20),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text("Close"),
                    ),
                  ],
                ),
              ),
            );
          },
          child: const Text(
            "Price",
            style: f14BoldPrimary,
          ),
        )
      ],
    );
  }
}

class ExpandableNameText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const ExpandableNameText({
    super.key,
    required this.text,
    this.style,
  });

  @override
  State<ExpandableNameText> createState() => _ExpandableNameTextState();
}

class _ExpandableNameTextState extends State<ExpandableNameText> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isExpanded = !isExpanded;
        });
      },
      child: Text(widget.text,
          maxLines: isExpanded ? null : 1,
          overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: widget.style ?? f16BoldBlack),
    );
  }
}
