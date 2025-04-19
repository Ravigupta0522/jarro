class PaginatedResponse<T> {
  final List<T> items;
  final int totalPages;
  final int currentPage;

  PaginatedResponse({
    required this.items,
    required this.totalPages,
    required this.currentPage,
  });
}
