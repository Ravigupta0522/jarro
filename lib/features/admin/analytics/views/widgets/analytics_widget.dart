import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/analytics/analytics_controller.dart';

class AnalyticsWidget extends GetView<AnalyticsController> {
  const AnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final invoices = controller.invoicesResponse.value?.data ?? [];
        final allItems = invoices.expand((inv) => inv.items ?? []).toList();
        final totalRevenue = _calculateTotalRevenue(allItems);
        final totalOrders = allItems.length;
        final avgOrderValue =
            totalOrders > 0 ? (totalRevenue / totalOrders).toDouble() : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: AnimatedShimmer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔹 Analytics Metrics (cards)
                      _buildMetricsCard(totalRevenue, totalOrders,
                          avgOrderValue, invoices.length),
                      verticalSpace20,

                      // 🔹 Top Selling Items Table
                      _buildTopSellingItemsTable(allItems),

                      verticalSpace20,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),

      // 🔹 Pagination
      bottomNavigationBar: buildPagination(),
    );
  }

  // 🔹 Utility Calculations

  double _calculateTotalRevenue(List<dynamic> items) {
    return items.fold<double>(
      0,
      (sum, item) =>
          sum +
          ((item.total ?? ((item.priceAtOrderTime ?? 0) * (item.quantity ?? 1)))
              .toDouble()),
    );
  }

  // 🔹 Overview Metric Cards

  Wrap _buildMetricsCard(double totalRevenue, int totalOrders,
      double avgOrderValue, int activeTables) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        _buildMetricCard(
            AppStrings.totalRevenue,
            "₹${totalRevenue.toStringAsFixed(2)}",
            AppStrings.fromLastMonth,
            Colors.green,
            LucideIcons.dollarSign),
        _buildMetricCard(AppStrings.totalOrders, "$totalOrders",
            AppStrings.fromLastMonth, Colors.blue, LucideIcons.shoppingBag),
        _buildMetricCard(
            AppStrings.avgOrderValue,
            "₹${avgOrderValue.toStringAsFixed(2)}",
            "- ${AppStrings.fromLastMonth}",
            Colors.purple,
            LucideIcons.calculator),
        _buildMetricCard(
            AppStrings.activeTables,
            "$activeTables",
            "$activeTables ${AppStrings.tablesServed}",
            Colors.orange,
            LucideIcons.users),
      ],
    );
  }

  // 🔹 Single Metric Card
  Widget _buildMetricCard(
      String title, String value, String change, Color color, IconData icon) {
    return _appBox(
      height: 90,
      width: 230,
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Text Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: f14BoldBlack),
              verticalSpace10,
              Text(value, style: f12SemiboldBlack),
              verticalSpace5,
              Text(
                change,
                style: TextStyle(
                  fontSize: 11,
                  color: change.contains("+") ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),

          // Right Icon
          Icon(icon, color: color, size: 32),
        ],
      ),
    );
  }

  // 🔹 Top Selling Items Table

  Widget _buildTopSellingItemsTable(List<dynamic> items) {
    // Aggregate items by name
    final itemMap = <String, Map<String, dynamic>>{};
    for (var item in items) {
      final name = item.name ?? "Unknown";
      final category = item.variantLabel ?? "Others";
      final totalPrice =
          (item.total ?? ((item.priceAtOrderTime ?? 0) * (item.quantity ?? 1)))
              .toDouble();

      if (itemMap.containsKey(name)) {
        itemMap[name]!['orders'] += item.quantity ?? 1;
        itemMap[name]!['revenue'] += totalPrice;
      } else {
        itemMap[name] = {
          'category': category,
          'orders': item.quantity ?? 1,
          'revenue': totalPrice,
        };
      }
    }

    // Sort by orders (desc)
    final sortedItems = itemMap.entries.toList()
      ..sort((a, b) =>
          (b.value['orders'] as int).compareTo(a.value['orders'] as int));

    return _appBox(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.topSellingItems, style: f18BoldBlack),
          verticalSpace10,
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.7),
              1: FlexColumnWidth(1.7),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
            },
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.grey.shade300, width: 0.5),
            ),
            children: [
              _buildTableHeaderRow(),
              ...sortedItems.map((e) => _buildTableRow(
                  e.key,
                  e.value['category'],
                  e.value['orders'].toString(),
                  "₹${(e.value['revenue'] as double).toStringAsFixed(2)}")),
            ],
          ),
        ],
      ),
    );
  }

  // 🔹 Table Header Row
  TableRow _buildTableHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      children: const [
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.itemName, style: f12SemiboldBlack),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.variantCategory, style: f12SemiboldBlack),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.orders, style: f12SemiboldBlack),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.revenue, style: f12SemiboldBlack),
        ),
      ],
    );
  }

  // 🔹 Table Data Row
  TableRow _buildTableRow(
      String item, String category, String orders, String revenue) {
    return TableRow(
      decoration: BoxDecoration(
        border:
            Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.3)),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(item, style: f14RegularBlack),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(category, style: f14RegularBlack),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(orders, style: f14RegularBlack),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(revenue, style: f14RegularBlack),
        ),
      ],
    );
  }

  // 🔹 Common Box Widget (local helper)

  Widget _appBox({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double borderRadius = 12,
    Color borderColor = const Color(0xFFDDDDDD),
    Color backgroundColor = Colors.white,
    double? height,
    double? width,
  }) {
    return Container(
      height: height,
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: child,
    );
  }

  Widget buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage(),
        currentPage: controller.currentPage(),
        totalItem: controller.totalItem(),
        limit: controller.limit(),
        onPageChanged: (page) {
          controller.currentPage(page);
          controller.fetchInvoice();
        },
      );
    });
  }
}
