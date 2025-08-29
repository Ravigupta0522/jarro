import 'package:flutter/material.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'name': 'Burger',
        'variant': 'Chicken & Cheese',
        'qty': '2',
        'price': '250',
        'total': '500'
      },
      {
        'name': 'Pizza',
        'variant': 'Pepperoni',
        'qty': '1',
        'price': '500',
        'total': '500'
      },
    ];

    final charges = {
      'subTotal': '1000',
      'serviceCharge': '100',
      'discount': '50',
      'taxes': [
        {'name': 'CGST', 'percentage': 5, 'amount': '50'},
        {'name': 'SGST', 'percentage': 5, 'amount': '50'},
      ],
      'grandTotal': '1150',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('New Invoice',
                        style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.settings),
                      label: const Text('Customize'),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.grey[100],
                        foregroundColor: Colors.black54,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Client & Table
                const Row(
                  children: [
                    Expanded(
                        child: _CustomTextField(
                            labelText: 'Client*', hintText: 'John Doe')),
                    SizedBox(width: 16),
                    Expanded(
                        child: _CustomTextField(
                            labelText: 'Table*', hintText: 'Table 7')),
                  ],
                ),
                const SizedBox(height: 16),

                const _CustomTextField(
                    labelText: 'Invoice ID*', hintText: 'INV-02971'),
                const SizedBox(height: 16),

                const Row(
                  children: [
                    Expanded(
                        child: _CustomTextField(
                            labelText: 'Issue Date*', hintText: '27/08/2025')),
                    SizedBox(width: 16),
                    Expanded(
                        child: _CustomTextField(
                            labelText: 'Payment Due*', hintText: '10 Days')),
                  ],
                ),
                const SizedBox(height: 16),

                const _CustomTextField(
                    labelText: 'Subject', hintText: 'Dinner Order'),

                const SizedBox(height: 24),

                // Table header
                const Row(
                  children: [
                    Expanded(
                        flex: 2,
                        child: Text('Item Name',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(width: 8),
                    Expanded(
                        flex: 2,
                        child: Text('Variant',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(width: 8),
                    Expanded(
                        flex: 1,
                        child: Text('Qty',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(width: 8),
                    Expanded(
                        flex: 1,
                        child: Text('Price',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(width: 8),
                    Expanded(
                        flex: 1,
                        child: Align(
                            alignment: Alignment.centerRight,
                            child: Text('Total',
                                style:
                                    TextStyle(fontWeight: FontWeight.bold)))),
                  ],
                ),
                const SizedBox(height: 16),

                // Invoice items
                Column(
                  children: items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                              flex: 2,
                              child: _CustomTextField(hintText: item['name']!)),
                          const SizedBox(width: 8),
                          Expanded(
                              flex: 2,
                              child:
                                  _CustomTextField(hintText: item['variant']!)),
                          const SizedBox(width: 8),
                          Expanded(
                              flex: 1,
                              child: _CustomTextField(hintText: item['qty']!)),
                          const SizedBox(width: 8),
                          Expanded(
                              flex: 1,
                              child:
                                  _CustomTextField(hintText: item['price']!)),
                          const SizedBox(width: 8),
                          Expanded(
                              flex: 1,
                              child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text('₹${item['total']}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)))),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                        label: const Text('Add Item')),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                        label: const Text('Add Expenses')),
                  ],
                ),
                const SizedBox(height: 24),

                // Summary
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Subtotal: ₹${charges['subTotal']}'),
                      // ...charges['taxes']
                      //     .map<Widget>((tax) => Text(
                      //         '${tax['name']} (${tax['percentage']}%): ₹${tax['amount']}'))
                      //     .toList(),
                      // Text('Service Charge: ₹${charges['serviceCharge']}'),
                      // Text('Discount: -₹${charges['discount']}'),
                      const Divider(),
                      Text('Grand Total: ₹${charges['grandTotal']}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Notes
                const _CustomTextField(
                    labelText: 'Notes', hintText: 'Add a note...', maxLines: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomTextField extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final int maxLines;

  const _CustomTextField({this.labelText, this.hintText, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null)
          Text(labelText!, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        TextField(
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            fillColor: Colors.grey[100],
            filled: true,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }
}
