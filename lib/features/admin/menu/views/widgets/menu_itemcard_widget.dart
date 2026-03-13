import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import '../../../../../core/helpers/exports.dart';

class MenuItemCard extends GetView<AppMenuController> {
  const MenuItemCard(this.menuItem, {super.key});
  final MenuItem menuItem;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (Helpers.isDesktop) {
        return _buildDesktop(context);
      } else {
        return MobileMenuItemCard(menuItem);
      }
    });
  }

  Widget _buildDesktop(BuildContext context) {
    return HoverWidget(builder: (isHovered) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.grey.withOpacity(0.3),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            img(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  namePriceRow(),
                  description(),
                  verticalSpace3,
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
    });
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
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        image: DecorationImage(
          image: NetworkImage(menuItem.imageUrls!.isEmpty
              ? AppStrings.foodImageUrl.tr
              : menuItem.imageUrls?.first ?? ''),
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
        onTap: () => controller.updateMenuAvailability(currentItem),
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
        HoverWidget(
          onTap: () {
            controller.selectedMenu(menuItem);
            controller.onEditMenuTap();
          },
          builder: (isHovered) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.edit,
              size: isHovered ? 27 : 25,
              color: isHovered
                  ? AppColors.primary.withOpacity(0.7)
                  : AppColors.primary,
            ),
          ),
        ),
        HoverWidget(
          onTap: () {
            Get.dialog(
              ConfirmationDialog(
                onConfirm: () => controller.deleteMenu(menuItem),
                message: AppStrings.deleteConfirmMessage.tr,
              ),
            );
          },
          builder: (isHovered) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.delete,
              size: isHovered ? 27 : 25,
              color: isHovered ? AppColors.red.withOpacity(0.7) : AppColors.red,
            ),
          ),
        ),
      ],
    );
  }

  Widget description() {
    return Text(
      (menuItem.description ?? '').toTitleCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: f12RegularGrey.copyWith(height: 1.2),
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
            style: f14BoldBlack,
          ),
        ),
        horizontalSpace10,
        TextButton(
          onPressed: () {
            Get.dialog(
              FractionallySizedBox(
                widthFactor: 0.5,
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
                              0: FlexColumnWidth(1.5),
                              1: FlexColumnWidth(1.5),
                              2: FlexColumnWidth(2.5),
                            },
                            children: [
                              TableRow(
                                decoration: const BoxDecoration(
                                    color: AppColors.greyLight),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(AppStrings.label.tr,
                                        style: f14BoldBlack),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(AppStrings.keyQuantity.tr,
                                        style: f14BoldBlack),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(AppStrings.price.tr,
                                        style: const TextStyle(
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
                                        variant.price != null
                                            ? variant.price!.toINRCurrency()
                                            : AppStrings.dash.tr,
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
                      child: Text(AppStrings.close.tr),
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
                      : AppStrings.dash.tr,
                  style: f16BoldPrimary.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey600),
                ),
                TextSpan(
                  text: firstVariant?.price?.toINRCurrency() ??
                      AppStrings.dash.tr,
                  style: f16BoldPrimary.copyWith(fontSize: 12),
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
            isExpanded ? AppStrings.showLess.tr : AppStrings.seeMore.tr,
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

// MobileMenuItemCard for mobile view
class MobileMenuItemCard extends GetView<AppMenuController> {
  final MenuItem menuItem;
  const MobileMenuItemCard(this.menuItem, {super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentItem = controller.menuList
          .firstWhere((m) => m.id == menuItem.id, orElse: () => menuItem);

      final isOn = currentItem.isAvailable == true;

      final firstVariant = menuItem.variants?.isNotEmpty == true
          ? menuItem.variants!.first
          : null;

      final imageUrl =
          (menuItem.imageUrls != null && menuItem.imageUrls!.isNotEmpty)
              ? menuItem.imageUrls!.first
              : AppStrings.foodImageUrl.tr;

      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.grey.withOpacity(0.3),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              child: Image.network(
                imageUrl,
                height: 60,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 60,
                    color: AppColors.greyLight,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported,
                        color: Colors.grey),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// NAME
                  Text(
                    (menuItem.name ?? '').toTitleCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: f13BoldBlack,
                  ),

                  verticalSpace3,

                  /// VARIANT + PRICE
                  GestureDetector(
                    onTap: () {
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
                                      border: TableBorder.all(
                                          color: AppColors.greyLight),
                                      columnWidths: const {
                                        0: FlexColumnWidth(1.5),
                                        1: FlexColumnWidth(1.5),
                                        2: FlexColumnWidth(2.5),
                                      },
                                      children: [
                                        TableRow(
                                          decoration: const BoxDecoration(
                                              color: AppColors.greyLight),
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Text(AppStrings.label.tr,
                                                  style: f14BoldBlack),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Text(
                                                  AppStrings.keyQuantity.tr,
                                                  style: f14BoldBlack),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Text(AppStrings.price.tr,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ),
                                          ],
                                        ),
                                        ...?menuItem.variants?.map((variant) {
                                          return TableRow(
                                            children: [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  (variant.label ?? '')
                                                      .toTitleCase(),
                                                  style: f14RegularGrey,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  (variant.quantityDesc ?? '')
                                                      .toTitleCase(),
                                                  style: f14RegularGrey,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  variant.price != null
                                                      ? variant.price!
                                                          .toINRCurrency()
                                                      : AppStrings.dash.tr,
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
                                child: Text(AppStrings.close.tr),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: firstVariant != null
                        ? RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: f12BoldPrimary, // base style
                              children: [
                                TextSpan(
                                  text: firstVariant.label!
                                      .capitalizeFirstLetter(),
                                  style: f12RegularGrey,
                                ),
                                // const TextSpan(text: " • "),
                                // TextSpan(
                                //   text: firstVariant.quantityDesc!
                                //       .capitalizeFirstLetter(),
                                //   style: f12RegularGrey,
                                // ),
                                const TextSpan(text: " / "),
                                TextSpan(
                                    text: firstVariant.price?.toINRCurrency() ??
                                        '',
                                    style: f12BoldPrimary),
                              ],
                            ),
                          )
                        : Text(
                            AppStrings.dash.tr,
                            style: f12BoldPrimary,
                          ),
                  ),

                  verticalSpace3,

                  /// DESCRIPTION
                  Text(
                    (menuItem.description ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: f10RegularGrey,
                  ),

                  verticalSpace5,

                  /// TIME + TOGGLE
                  Row(
                    children: [
                      const Icon(Icons.timer,
                          size: 12, color: AppColors.primary),
                      const SizedBox(width: 3),
                      Text(
                        "${menuItem.preparationTime ?? 0}m",
                        style: f10RegularGrey,
                      ),
                    ],
                  ),

                  verticalSpace6,

                  /// EDIT + DELETE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            controller.updateMenuAvailability(currentItem),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 38,
                          height: 20,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: isOn ? AppColors.green : AppColors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Align(
                            alignment: isOn
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap: () {
                              controller.selectedMenu(menuItem);
                              controller.onEditMenuTap();
                            },
                            child: const Icon(Icons.edit,
                                size: 22, color: AppColors.primary),
                          ),
                          horizontalSpace15,
                          GestureDetector(
                            onTap: () {
                              Get.dialog(
                                ConfirmationDialog(
                                  onConfirm: () =>
                                      controller.deleteMenu(menuItem),
                                  message: AppStrings.deleteConfirmMessage.tr,
                                ),
                              );
                            },
                            child: const Icon(Icons.delete,
                                size: 22, color: AppColors.red),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
