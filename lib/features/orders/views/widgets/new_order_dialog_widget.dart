import 'package:vfoods/core/helpers/exports.dart';

class NewOrderDialogWidget extends StatelessWidget {
  const NewOrderDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: 400,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: Helpers.height * 0.7, // dialog max 70% height
            ),
            child: Column(
              children: [
                // 🔼 Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // 🛒 Order Icon
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.orange.shade100,
                          child: Icon(
                            Icons.shopping_bag,
                            size: 40,
                            color: Colors.orange.shade800,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // 📝 Title
                        Text(
                          "New Order Request",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade900,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 🧾 Order Details
                        Text(
                          "Order ID: ORD34242\nCustomer: FLANE\nTable: 3",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // 📦 Expandable Product List
                        ExpansionTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          collapsedBackgroundColor: Colors.grey.shade100,
                          backgroundColor: Colors.grey.shade50,
                          title: Text(
                            "View Products (4)",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: 4,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                return ListTile(
                                  dense: true,
                                  title: Text("Product ${index + 1}"),
                                  subtitle: const Text("Qty: 2"),
                                  trailing: const Text(
                                    "₹60",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 8,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text(
                                    "Total",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "₹200",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // 🔽 Fixed Buttons at Bottom
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        backgroundColor: AppColors.green,
                        onPressed: () {},
                        text: "Accept",
                      ),
                    ),
                    horizontalSpace10,
                    Expanded(
                      flex: 1,
                      child: PrimaryButton(
                        backgroundColor: AppColors.red,
                        onPressed: () {},
                        text: "Reject",
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
