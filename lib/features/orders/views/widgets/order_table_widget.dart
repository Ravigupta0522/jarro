import '../../../../core/helpers/exports.dart';

//Order Table
class OrderTable extends StatelessWidget {
  const OrderTable({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.primary), // Adjust color as needed
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal, // Enables horizontal scrolling
            child: DataTable(
              columnSpacing:
                  constraints.maxWidth > 600 ? 16 : 8, // Adjust spacing
              columns: const [
                DataColumn(label: Text("ORDER ID")),
                DataColumn(label: Text("CUSTOMER")),
                DataColumn(label: Text("ITEMS")),
                DataColumn(label: Text("TOTAL")),
                DataColumn(label: Text("STATUS")),
                DataColumn(label: Text("TIME")),
                DataColumn(label: Text("ACTIONS")),
              ],
              rows: [
                buildRow("#ORD-001", "John Doe", "Chicken Burger x2", "\$35.98",
                    "Preparing", "5 mins ago"),
                buildRow("#ORD-002", "Jane Smith", "Veggie Pizza x1", "\$15.99",
                    "Delivered", "15 mins ago"),
              ],
            ),
          ),
        );
      },
    );
  }

  DataRow buildRow(String orderId, String customer, String items, String total,
      String status, String time) {
    return DataRow(cells: [
      DataCell(
          Text(orderId, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Text(customer)),
      DataCell(Text(items)),
      DataCell(
          Text(total, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: status == "Preparing"
              ? Colors.yellow.shade100
              : Colors.green.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(status),
      )),
      DataCell(Text(time)),
      DataCell(Row(
        children: [
          DropdownButton(
            value: "Change Status",
            style: f12BoldBlack,
            items: ["Change Status", "Preparing", "Completed"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (value) {},
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {},
            child: const Text("View", style: TextStyle(color: AppColors.blue)),
          ),
        ],
      )),
    ]);
  }
}
