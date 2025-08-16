import 'package:flutter/material.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/add_cart/views/order_summry_widgets.dart';

class CheckoutUI extends StatefulWidget {
  @override
  State<CheckoutUI> createState() => _CheckoutUIState();
}

class _CheckoutUIState extends State<CheckoutUI> {
  int quantity = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout Orders"),
        leading: const BackButton(),
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order Summary',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.green),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text('Add Items',
                        style: TextStyle(color: Colors.green)),
                  ),
                ],
              ),
              SizedBox(height: 12),
              const SizedBox(
                height: 250,
                child: Row(
                  children: [
                    Expanded(
                      child: TotalOrderList(),
                    ),
                  ],
                ),
              ),
              buildOptionTile(Icons.payment, 'Payment Methods'),
              buildOptionTile(Icons.local_offer, 'Get Discounts'),
              // Price details
              priceRow("Subtotal", "\$24.00"),
              priceRow("Delivery Fee", "\$2.00"),
              const Divider(),
              priceRow("Total", "\$26.00", bold: true),
              PrimaryButton(
                onPressed: () {
                  Get.to(CheckoutUI());
                },
                text: 'Place Order - \$${(26.0 * quantity).toStringAsFixed(2)}',
              )
            ],
          ),
        ),
      ),
    );
  }
}

// Price row
Widget priceRow(String title, String value, {bool bold = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            )),
        Text(value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            )),
      ],
    ),
  );
}

class TotalOrderList extends StatelessWidget {
  const TotalOrderList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (_, index) => OordrSammry(
        image: Assets.icons.pizza.path,
        title: 'Vegetarian Noodles',
        rating: '4.9',
        reviews: '(2.3k)',
        price: '\$2.00',
        isFavorite: true,
      ),
    );
  }
}

Widget buildOptionTile(IconData icon, String title) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: AppColors.grey.withOpacity(0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        )
      ],
    ),
    child: ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
    ),
  );
}
