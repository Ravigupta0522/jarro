import 'package:auto_size_text/auto_size_text.dart';
import 'package:readmore/readmore.dart';
import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import '../../../../../core/common/widgets/confirmation_dialog.dart';
import '../../../../../core/helpers/exports.dart';

class MenuItemCard extends GetView<AppMenuController> {
  const MenuItemCard(this.menuItem, {super.key});
  final MenuItem menuItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1),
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
                description(),
                verticalSpace5,
                preprationTime(),
                verticalSpace5,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    itemStatus(menuItem),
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

  Row preprationTime() {
    return Row(
      children: [
        const Icon(Icons.timer, size: 14, color: AppColors.primary),
        const SizedBox(width: 5),
        Text(
          "${menuItem.preparationTime} min",
          style: f14RegularPrimary,
        ),
      ],
    );
  }

  Container img() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        image: DecorationImage(
          image: NetworkImage(menuItem.imageUrls!.isEmpty
              ? AppStrings.foodImageUrl
              : '${AppConstants.baseUrl}/${menuItem.imageUrls?.first}'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget itemStatus(MenuItem menuItem) {
    return Obx(() {
      // Find the latest menu item from controller's menuList
      final currentItem = controller.menuList
          .firstWhere((m) => m.id == menuItem.id, orElse: () => menuItem);
      final isOn = currentItem.isAvailable == true;

      return GestureDetector(
        onTap: () => controller.toggleAvailability(currentItem),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 60,
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isOn ? AppColors.green : AppColors.red,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Align(
            alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black12,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  )
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Row editDeleteButton() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.edit, size: 25, color: AppColors.primary),
          onPressed: () {
            controller.selectedMenu(menuItem);
            controller.onEditMenuTap();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete, size: 25, color: AppColors.red),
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
      (menuItem.description ?? '').toTitleCase(),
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
    final firstVariant =
        menuItem.variants?.isNotEmpty == true ? menuItem.variants!.first : null;

    return Row(
      children: [
        Expanded(
          child: ExpandableNameText(
            text: (menuItem.name ?? '').toTitleCase(),
            style: f16BoldBlack,
          ),
        ),
        horizontalSpace10,
        TextButton(
          onPressed: () {
            Get.dialog(
              FractionallySizedBox(
                widthFactor: 0.9,
                child: AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text(
                    (menuItem.name ?? '').toTitleCase(),
                    style: f16BoldPrimary,
                  ),
                  content: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: Get.height * 0.6,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 600,
                        child: SingleChildScrollView(
                          child: Table(
                            border: TableBorder.all(color: AppColors.greyLight),
                            columnWidths: const {
                              0: FlexColumnWidth(4),
                              1: FlexColumnWidth(2),
                              2: FlexColumnWidth(2),
                            },
                            children: [
                              const TableRow(
                                decoration:
                                    BoxDecoration(color: AppColors.greyLight),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text("Label",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text("Quantity",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text("Price",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              ...?menuItem.variants?.map((variant) {
                                return TableRow(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        (variant.label ?? '').toTitleCase(),
                                        style: f14RegularGrey,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        (variant.quantityDesc ?? '')
                                            .toTitleCase(),
                                        style: f14RegularGrey,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        variant.price?.toINRCurrency() ?? "-",
                                        style: f14RegularGrey,
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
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
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: firstVariant != null
                      ? "${(firstVariant.label ?? '').toTitleCase()} | "
                      : "-",
                  style: f16BoldPrimary.copyWith(fontSize: 12),
                ),
                TextSpan(
                  text: firstVariant?.price?.toINRCurrency() ?? '-',
                  style: f16BoldPrimary.copyWith(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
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
      onTap: () => setState(() => isExpanded = !isExpanded),
      child: Text(
        widget.text.toTitleCase(),
        maxLines: isExpanded ? null : 1,
        overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        style: widget.style ?? f16BoldBlack,
      ),
    );
  }
}

class ExpandableDescription extends StatefulWidget {
  final String text;
  const ExpandableDescription({super.key, required this.text});

  @override
  State<ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<ExpandableDescription> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => isExpanded = !isExpanded),
          child: AutoSizeText(
            widget.text.toTitleCase(),
            style: f14RegularGrey,
            maxLines: isExpanded ? 100 : 2, // expand/collapse
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 2),
        GestureDetector(
          onTap: () => setState(() => isExpanded = !isExpanded),
          child: Text(
            isExpanded ? AppStrings.showLess : AppStrings.seemore,
            style: f14RegularGrey.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

extension StringTitleCase on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
}
