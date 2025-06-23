import 'package:flutter/material.dart';
import 'package:vfoods/core/common/theme/colors.dart';

class CommonPaginationWidget extends StatelessWidget {
  const CommonPaginationWidget({
    super.key,
    required this.totlaPage,
    required this.currentPage,
    required this.totlaItem,
    this.limit = 20,
    required this.onPageChanged,
  });
  final int totlaPage;
  final int currentPage;
  final int totlaItem;
  final int limit;
  final void Function(int page) onPageChanged;

  bool get isFirstPage => currentPage <= 1;
  bool get isLastPage => currentPage >= totlaPage;

  List<int> getVisiblePages() {
    const windowSize = 3; // Number of pages to show around current
    List<int> pages = [];

    pages.add(1);
    if (currentPage > windowSize) {
      pages.add(-1); // Ellipsis placeholder
    }

    for (int i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i > 1 && i < totlaPage) {
        pages.add(i);
      }
    }

    if (currentPage < totlaPage - windowSize) {
      pages.add(-1);
    }

    if (totlaPage > 1) {
      pages.add(totlaPage);
    }
    return pages.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    final pages = getVisiblePages();

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 2,
        horizontal: 20,
      ),
      color: AppColors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed:
                isFirstPage ? null : () => onPageChanged(currentPage - 1),
          ),
          ...pages.map((page) {
            if (page == -1) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('...'),
              );
            }
            final isSelected = page == currentPage;

            return GestureDetector(
              onTap: () => onPageChanged(page),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Text(
                  '$page',
                  style: TextStyle(
                    color: isSelected ? AppColors.white : AppColors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: isLastPage ? null : () => onPageChanged(currentPage + 1),
          ),
        ],
      ),
    );
  }
}
