import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/analytics/analytics_controller.dart';

class AnalyticsWidget extends GetView<AnalyticsController> {
  const AnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Overview of your restaurant's performance",
                style: f16RegularGrey),
            verticalSpace16,
            _buildMetricsCard(),
            verticalSpace20,
            _buildChartsSection(),
            verticalSpace20,
            _buildTopSellingItemsTable(),
          ],
        ),
      ]),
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

  /// 📌 Revenue Overview & Orders Timeline Section
  Widget _buildChartsSection() {
    return Row(
      children: [
        Expanded(child: _buildChartCard("Revenue Overview")),
        horizontalSpace16,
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
        child: Text(
          "$title Placeholder",
          style: f14RegularLightGrey,
        ),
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
          const Text(
            "Top Selling Items",
            style: f18RegularWhite,
          ),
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
          child: Text("ITEM NAME", style: f12RegularWhite),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text("CATEGORY", style: f12RegularWhite),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text("ORDERS", style: f12RegularWhite),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text("REVENUE", style: f12RegularWhite),
        ),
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
          child: Text(
            item,
            style: f14RegularLightGrey,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            category,
            style: f14RegularLightGrey,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            orders,
            style: f14RegularLightGrey,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            revenue,
            style: f14RegularLightGrey,
          ),
        ),
      ],
    );
  }
}
