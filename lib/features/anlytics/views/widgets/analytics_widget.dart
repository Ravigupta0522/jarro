import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/anlytics/analytics_controller.dart';

class AnalyticsWidget extends GetView<AnalyticsController> {
  const AnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Overview of your restaurant's performance",
                  style: f16RegularGrey),
              const SizedBox(height: 16),
              _buildMetricsCard(),
              const SizedBox(height: 20),
              _buildChartsSection(),
              const SizedBox(height: 20),
              _buildTopSellingItemsTable(),
            ],
          ),
        ]),
      ),
    );
  }

  /// 📌 Metrics Grid (Total Revenue, Orders, etc.)
  Wrap _buildMetricsCard() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        _buildMetricCard("Total Revenue", "\$24,563", "+12.5% from last month",
            Colors.green, LucideIcons.dollarSign),
        _buildMetricCard("Total Orders", "1,483", "+8.2% from last month",
            Colors.blue, LucideIcons.lock),
        _buildMetricCard("Average Order Value", "\$16.54",
            "-2.3% from last month", Colors.purple, LucideIcons.calculator),
        _buildMetricCard("Active Tables", "12/15", "80% occupancy",
            Colors.orange, LucideIcons.users),
      ],
    );
  }

  /// 📌 Single Metric Card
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
              const SizedBox(height: 10),
              Text(value, style: f12SemiboldWhite),
              const SizedBox(height: 5),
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

  /// 📌 Revenue Overview & Orders Timeline Section
  Widget _buildChartsSection() {
    return Row(
      children: [
        Expanded(child: _buildChartCard("Revenue Overview")),
        const SizedBox(width: 16),
        Expanded(child: _buildChartCard("Orders Timeline")),
      ],
    );
  }

  /// 📌 Single Chart Placeholder Card
  Widget _buildChartCard(String title) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text("$title Placeholder",
            style: TextStyle(color: Colors.grey[500])),
      ),
    );
  }

  /// 📌 Top Selling Items Table
  Widget _buildTopSellingItemsTable() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Top Selling Items",
              style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
            },
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.grey.shade700, width: 0.5),
            ),
            children: [
              _buildTableHeaderRow(),
              _buildTableRow("Margherita Pizza", "Pizza", "245", "\$2,940"),
              _buildTableRow("Caesar Salad", "Salads", "187", "\$1,496"),
              _buildTableRow("Chicken Wings", "Appetizers", "156", "\$1,248"),
            ],
          ),
        ],
      ),
    );
  }

  /// 📌 Table Header Row
  TableRow _buildTableHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade700)),
      ),
      children: const [
        Padding(
            padding: EdgeInsets.all(8),
            child: Text("ITEM NAME", style: TextStyle(color: Colors.white))),
        Padding(
            padding: EdgeInsets.all(8),
            child: Text("CATEGORY", style: TextStyle(color: Colors.white))),
        Padding(
            padding: EdgeInsets.all(8),
            child: Text("ORDERS", style: TextStyle(color: Colors.white))),
        Padding(
            padding: EdgeInsets.all(8),
            child: Text("REVENUE", style: TextStyle(color: Colors.white))),
      ],
    );
  }

  /// 📌 Single Table Row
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
            child: Text(item, style: const TextStyle(color: Colors.white70))),
        Padding(
            padding: const EdgeInsets.all(8),
            child:
                Text(category, style: const TextStyle(color: Colors.white70))),
        Padding(
            padding: const EdgeInsets.all(8),
            child: Text(orders, style: const TextStyle(color: Colors.white70))),
        Padding(
            padding: const EdgeInsets.all(8),
            child:
                Text(revenue, style: const TextStyle(color: Colors.white70))),
      ],
    );
  }
}
