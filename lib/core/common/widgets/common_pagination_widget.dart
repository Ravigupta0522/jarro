import 'package:vfoods/core/common/models/common_paginated_response.dart';

import '../../helpers/exports.dart';

class CommonPaginatedList<T> extends StatefulWidget {
  final Future<PaginatedResponse<T>> Function(int page) fetchPageData;
  final Widget Function(T item) itemBuilder;

  const CommonPaginatedList({
    super.key,
    required this.fetchPageData,
    required this.itemBuilder,
  });

  @override
  State<CommonPaginatedList<T>> createState() => _CommonPaginatedListState<T>();
}

class _CommonPaginatedListState<T> extends State<CommonPaginatedList<T>> {
  int currentPage = 1;
  late Future<PaginatedResponse<T>> futureData;

  @override
  void initState() {
    super.initState();
    futureData = widget.fetchPageData(currentPage);
  }

  void _goToPage(int page) {
    setState(() {
      currentPage = page;
      futureData = widget.fetchPageData(currentPage);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PaginatedResponse<T>>(
      future: futureData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
          return const Center(child: Text('No data found'));
        }

        final data = snapshot.data!;
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: data.items.length,
                itemBuilder: (context, index) =>
                    widget.itemBuilder(data.items[index]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed:
                      currentPage > 1 ? () => _goToPage(currentPage - 1) : null,
                ),
                for (int i = 1; i <= data.totalPages; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton(
                      onPressed: () => _goToPage(i),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            i == currentPage ? Colors.blue : Colors.grey,
                      ),
                      child: Text('$i'),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: currentPage < data.totalPages
                      ? () => _goToPage(currentPage + 1)
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
