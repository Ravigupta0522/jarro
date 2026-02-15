import 'package:readmore/readmore.dart';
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
      return AnimatedShimmer(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -5.0, 0.0))
              : Matrix4.identity(),
          width: 270,
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.black12,
                blurRadius: isHovered ? 12 : 4,
                spreadRadius: isHovered ? 2 : 1,
                offset: isHovered ? const Offset(0, 8) : const Offset(0, 0),
              ),
            ],
            border: isHovered
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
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
      height: 150,
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        image: DecorationImage(
          image: NetworkImage(menuItem.imageUrls!.isEmpty
              ? AppStrings.foodImageUrl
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
                message: AppStrings.deleteConfirmMessage,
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
    return ReadMoreText(
      (menuItem.description ?? '').toTitleCase(),
      trimLines: 2,
      colorClickableText: AppColors.primary,
      trimMode: TrimMode.Line,
      trimCollapsedText: AppStrings.seeMore,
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
                              0: FlexColumnWidth(1.5),
                              1: FlexColumnWidth(1.5),
                              2: FlexColumnWidth(2.5),
                            },
                            children: [
                              const TableRow(
                                decoration:
                                    BoxDecoration(color: AppColors.greyLight),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text(AppStrings.label,
                                        style: f14BoldBlack),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text(AppStrings.keyQuantity,
                                        style: f14BoldBlack),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text(AppStrings.price,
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
                                        variant.price != null
                                            ? variant.price!.toINRCurrency()
                                            : AppStrings.dash,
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
                      child: const Text(AppStrings.close),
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
                      : AppStrings.dash,
                  style: f16BoldPrimary.copyWith(fontSize: 12),
                ),
                TextSpan(
                  text: firstVariant?.price?.toINRCurrency() ?? AppStrings.dash,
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
            isExpanded ? AppStrings.showLess : AppStrings.seeMore,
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
              : AppStrings.foodImageUrl;

      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.greyLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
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
                height: 85,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 85,
                    color: AppColors.greyLight,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported,
                        color: Colors.grey),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(8),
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
                                        const TableRow(
                                          decoration: BoxDecoration(
                                              color: AppColors.greyLight),
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text(AppStrings.label,
                                                  style: f14BoldBlack),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text(
                                                  AppStrings.keyQuantity,
                                                  style: f14BoldBlack),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text(AppStrings.price,
                                                  style: TextStyle(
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
                                                      : AppStrings.dash,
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
                                child: const Text(AppStrings.close),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Text(
                      firstVariant != null
                          ? "${firstVariant.label ?? ''} • ${firstVariant.price?.toINRCurrency() ?? ''}"
                          : AppStrings.dash,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: f12RegularGrey,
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
                                size: 16, color: AppColors.primary),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              Get.dialog(
                                ConfirmationDialog(
                                  onConfirm: () =>
                                      controller.deleteMenu(menuItem),
                                  message: AppStrings.deleteConfirmMessage,
                                ),
                              );
                            },
                            child: const Icon(Icons.delete,
                                size: 16, color: AppColors.red),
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
