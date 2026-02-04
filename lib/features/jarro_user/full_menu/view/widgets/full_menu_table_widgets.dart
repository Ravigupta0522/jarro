import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

import 'package:vfoods/features/jarro_user/user_widgets/add_item_button.dart';

// --- Shared Cell Widget ---
class FullMenuCell extends StatelessWidget {
  final Widget child;
  final int flex;
  final Alignment alignment;
  final bool isLast;

  const FullMenuCell({
    super.key,
    required this.child,
    required this.flex,
    this.alignment = Alignment.centerLeft,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(right: BorderSide(color: Colors.grey, width: 0.5)),
        ),
        alignment: alignment,
        child: child,
      ),
    );
  }
}

// --- Main Table Header ---
class FullMenuTableHeader extends StatelessWidget {
  const FullMenuTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        border:
            const Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderCell(AppStrings.sNo, flex: 1),
            _buildHeaderCell(AppStrings.itemName,
                flex: 4, textAlign: TextAlign.left),
            _buildHeaderCell(AppStrings.variant,
                flex: 3, textAlign: TextAlign.left),
            _buildHeaderCell(AppStrings.price,
                flex: 2, textAlign: TextAlign.left),
            _buildHeaderCell(AppStrings.action, flex: 2, isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text,
      {required int flex,
      TextAlign textAlign = TextAlign.center,
      bool isLast = false}) {
    return FullMenuCell(
      flex: flex,
      alignment: textAlign == TextAlign.center
          ? Alignment.center
          : Alignment.centerLeft,
      isLast: isLast,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.black,
          fontSize: 14,
        ),
        textAlign: textAlign,
      ),
    );
  }
}

// --- Category Header Row ---
class FullMenuCategoryHeader extends StatelessWidget {
  final String categoryName;
  final String startIndex;
  final Color backgroundColor;

  const FullMenuCategoryHeader({
    super.key,
    required this.categoryName,
    required this.startIndex,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border:
            const Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // "No." column for category header
            Expanded(
              flex: 1,
              child: Container(
                decoration: const BoxDecoration(
                  border:
                      Border(right: BorderSide(color: Colors.grey, width: 0.5)),
                ),
                alignment: Alignment.center,
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Text(
                  startIndex,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
            // Category Name spanning the rest
            Expanded(
              flex: 11,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                alignment: Alignment.centerLeft,
                child: Text(
                  categoryName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Item Row ---
class FullMenuItemRow extends StatelessWidget {
  final MenuItem item;
  final int index;

  const FullMenuItemRow({
    super.key,
    required this.item,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final firstVariant = (item.variants != null && item.variants!.isNotEmpty)
        ? item.variants!.first
        : null;

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // No.
            FullMenuCell(
              flex: 1,
              alignment: Alignment.center,
              child: Text(
                "$index",
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),

            // Item Name
            FullMenuCell(
              flex: 4,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      (item.imageUrls != null && item.imageUrls!.isNotEmpty)
                          ? item.imageUrls!.first
                          : "",
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 30,
                          height: 30,
                          color: Colors.grey[200],
                          child: const Icon(Icons.fastfood,
                              size: 15, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.name ?? "",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Variant
            FullMenuCell(
              flex: 3,
              alignment: Alignment.centerLeft,
              child: Text(
                firstVariant?.label ?? "-",
                style: const TextStyle(fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Price
            FullMenuCell(
              flex: 2,
              alignment: Alignment.centerLeft,
              child: Text(
                firstVariant != null
                    ? "${AppStrings.rupeeSymbol} ${firstVariant.price}"
                    : "-",
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),

            // Action
            FullMenuCell(
              flex: 2,
              alignment: Alignment.center,
              isLast: true,
              child: AddItemButtonWidget(
                menuItem: item,
                width: 70,
                height: 30,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
