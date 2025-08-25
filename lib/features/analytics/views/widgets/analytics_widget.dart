import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/analytics/analytics_controller.dart';

class AnalyticsWidget extends GetView<AnalyticsController> {
  const AnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final invoices = controller.invoicesResponse.value?.data ?? [];
        final allItems = invoices.expand((inv) => inv.items ?? []).toList();

        final totalRevenue = allItems.fold<double>(
          0,
          (sum, item) =>
              sum +
              ((item.total ??
                      ((item.priceAtOrderTime ?? 0) * (item.quantity ?? 1)))
                  .toDouble()),
        );

        final totalOrders = allItems.length;
        final avgOrderValue =
            totalOrders > 0 ? (totalRevenue / totalOrders).toDouble() : 0.0;

        return ListView(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(AppStrings.overviewTitle, style: f16RegularGrey),
                verticalSpace16,
                _buildMetricsCard(
                    totalRevenue, totalOrders, avgOrderValue, invoices.length),
                // verticalSpace20,
                // _buildChartsSection(),
                verticalSpace20,
                _buildTopSellingItemsTable(allItems),
              ],
            ),
          ],
        );
      }),
    );
  }

  Wrap _buildMetricsCard(double totalRevenue, int totalOrders,
      double avgOrderValue, int activeTables) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        _buildMetricCard(
            AppStrings.totalRevenue,
            "\$${totalRevenue.toStringAsFixed(2)}",
            AppStrings.fromLastMonth,
            Colors.green,
            LucideIcons.dollarSign),
        _buildMetricCard(AppStrings.totalOrders, "$totalOrders",
            AppStrings.fromLastMonth, Colors.blue, LucideIcons.lock),
        _buildMetricCard(
            AppStrings.avgOrderValue,
            "\$${avgOrderValue.toStringAsFixed(2)}",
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

  Widget _buildMetricCard(
      String title, String value, String change, Color color, IconData icon) {
    return Container(
      height: 80,
      width: 230,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: f10RegularWhite),
              verticalSpace10,
              Text(value, style: f12SemiboldWhite),
              verticalSpace5,
              Text(change,
                  style: TextStyle(
                      fontSize: 10,
                      color: change.contains("+") ? Colors.green : Colors.red)),
            ],
          ),
          Icon(icon, color: color, size: 32),
        ],
      ),
    );
  }

  // Widget _buildChartsSection() {
  //   return Row(
  //     children: [
  //       Expanded(child: _buildChartCard(AppStrings.revenueOverview)),
  //       horizontalSpace16,
  //       Expanded(child: _buildChartCard(AppStrings.ordersTimeline)),
  //     ],
  //   );
  // }

  Widget _buildChartCard(String title) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text("$title ${AppStrings.placeholder}",
            style: f14RegularLightGrey),
      ),
    );
  }

  Widget _buildTopSellingItemsTable(List<dynamic> items) {
    final Map<String, Map<String, dynamic>> itemMap = {};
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

    final sortedItems = itemMap.entries.toList()
      ..sort((a, b) =>
          (b.value['orders'] as int).compareTo(a.value['orders'] as int));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.topSellingItems, style: f18RegularWhite),
          verticalSpace10,
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.7),
              1: FlexColumnWidth(1.7),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
            },
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.grey.shade700, width: 0.5),
            ),
            children: [
              _buildTableHeaderRow(),
              ...sortedItems.map((e) => _buildTableRow(
                  e.key,
                  e.value['category'],
                  e.value['orders'].toString(),
                  "\$${(e.value['revenue'] as double).toStringAsFixed(2)}")),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _buildTableHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade700)),
      ),
      children: const [
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.itemName, style: f12RegularWhite),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.variantCategory, style: f12RegularWhite),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.orders, style: f12RegularWhite),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(AppStrings.revenue, style: f12RegularWhite),
        ),
      ],
    );
  }

  TableRow _buildTableRow(
      String item, String category, String orders, String revenue) {
    return TableRow(
      decoration: BoxDecoration(
        border:
            Border(bottom: BorderSide(color: Colors.grey.shade700, width: 0.3)),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(item, style: f14RegularLightGrey),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(category, style: f14RegularLightGrey),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(orders, style: f14RegularLightGrey),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(revenue, style: f14RegularLightGrey),
        ),
      ],
    );
  }
}
