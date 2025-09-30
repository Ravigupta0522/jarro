import 'package:flutter/material.dart';
import 'package:vfoods/core/common/theme/colors.dart';

class CommonPaginationWidget extends StatelessWidget {
  CommonPaginationWidget({
    super.key,
    required this.totalPage,
    required this.currentPage,
    required this.totalItem,
    this.limit = 20,
    required this.onPageChanged,
  }) {
    _scrollController = ScrollController(initialScrollOffset: 0);
  }

  final int totalPage;
  final int currentPage;
  final int totalItem;
  final int limit;
  final void Function(int page) onPageChanged;

  late final ScrollController _scrollController;

  bool get isFirstPage => currentPage <= 1;
  bool get isLastPage => currentPage >= totalPage;

  List<int> getVisiblePages() {
    const windowSize = 3;
    List<int> pages = [];
    pages.add(1);
    if (currentPage > windowSize) pages.add(-1);
    for (int i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i > 1 && i < totalPage) pages.add(i);
    }
    if (currentPage < totalPage - windowSize) pages.add(-1);
    if (totalPage > 1) pages.add(totalPage);
    return pages.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    final pages = getVisiblePages();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 20),
      color: AppColors.transparent,
      child: SingleChildScrollView(
        controller: _scrollController, // ← start se scroll
        scrollDirection: Axis.horizontal,
        child: Row(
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
              onPressed:
                  isLastPage ? null : () => onPageChanged(currentPage + 1),
            ),
          ],
        ),
      ),
    );
  }
}
