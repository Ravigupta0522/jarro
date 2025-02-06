import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/product/product_controller.dart';

class ProductWidget extends GetView<ProductController> {
  ProductWidget({super.key});

  final List<Map<String, String>> vendors = [
    {"name": "Amit", "phone": "N/A", "payable": "N/A"},
    {"name": "Ravi", "phone": "N/A", "payable": "N/A"},
    {"name": "Vijay Raj", "phone": "N/A", "payable": "N/A"},
    {"name": "Vineet", "phone": "N/A", "payable": "N/A"},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0), // Adds space around the table
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Expanded(
              child: DataTable(
                columnSpacing: 30, // Space between columns
                border: const TableBorder(
                  horizontalInside: BorderSide(width: 1, color: Colors.grey),
                  verticalInside: BorderSide(width: 1, color: Colors.grey),
                ),
                columns: const [
                  DataColumn(
                      label: Text('VENDOR DISPLAY NAME',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(
                      label: Text('WORK PHONE',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(
                      label: Text('PAYABLE',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: vendors.map((vendor) {
                  return DataRow(cells: [
                    DataCell(Text(vendor["name"]!,
                        style: const TextStyle(fontSize: 16))),
                    DataCell(Text(vendor["phone"]!,
                        style: const TextStyle(fontSize: 16))),
                    DataCell(Text(vendor["payable"]!,
                        style: const TextStyle(fontSize: 16))),
                  ]);
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
