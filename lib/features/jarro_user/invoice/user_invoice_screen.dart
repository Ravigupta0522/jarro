import 'package:vfoods/core/helpers/exports.dart';

class UserInvoiceScreen extends StatelessWidget {
  const UserInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Invoices'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _invoiceCard('INV-001', '01 Oct 2025', '₹450.00', 'Paid'),
          _invoiceCard('INV-002', '28 Sep 2025', '₹320.00', 'Pending'),
          _invoiceCard('INV-003', '20 Sep 2025', '₹210.00', 'Paid'),
          _invoiceCard('INV-004', '15 Sep 2025', '₹150.00', 'Cancelled'),
        ],
      ),
    );
  }

  Widget _invoiceCard(String id, String date, String amount, String status) {
    Color statusColor;
    switch (status) {
      case 'Paid':
        statusColor = Colors.green;
        break;
      case 'Pending':
        statusColor = Colors.orange;
        break;
      case 'Cancelled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.receipt_long, color: AppColors.primary),
        title: Text('Invoice $id', style: f16BoldBlack),
        subtitle: Text('Date: $date\nAmount: $amount'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
