import 'package:vfoods/core/helpers/exports.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        elevation: 1,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          NotificationCard(
            icon: Icons.cancel,
            iconColor: Colors.red,
            title: "Orders Cancelled!",
            date: "19 Dec, 2022",
            time: "20:50 PM",
            message:
                "You have canceled an order at Burger Hut. We apologize for your inconvenience. We will try to improve our service next time 😢",
            isNew: true,
          ),
          NotificationCard(
            icon: Icons.lock,
            iconColor: Colors.green,
            title: "Orders Successful!",
            date: "19 Dec, 2022",
            time: "20:49 PM",
            message:
                "You have placed an order at Burger Hut and paid \$24. Your food will arrive soon. Enjoy our services 😋",
            isNew: true,
          ),
          NotificationCard(
            icon: Icons.new_releases,
            iconColor: Colors.orange,
            title: "New Services Available!",
            date: "14 Dec, 2022",
            time: "10:52 AM",
            message:
                "You can now make multiple food orders at one time. You can also cancel your orders.",
          ),
          NotificationCard(
            icon: Icons.credit_card,
            iconColor: Colors.blue,
            title: "Credit Card Connected!",
            date: "12 Dec, 2022",
            time: "15:38 PM",
            message:
                "Your credit card has been successfully linked with Foodu. Enjoy our services.",
          ),
          NotificationCard(
            icon: Icons.person,
            iconColor: Colors.teal,
            title: "Account Setup Successful!",
            date: "12 Dec, 2022",
            time: "14:27 PM",
            message:
                "Your account creation is successful, you can now experience our services.",
          ),
        ],
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String date;
  final String time;
  final String message;
  final bool isNew;

  const NotificationCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.date,
    required this.time,
    required this.message,
    this.isNew = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 1),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.15),
                child: Icon(icon, color: iconColor),
              ),
              horizontalSpace10,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(title, style: f16RegularBlack),
                        if (isNew)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text("New",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ),
                      ],
                    ),
                    verticalSpace5,
                    Text("$date  |  $time", style: f12RegularGrey),
                  ],
                ),
              ),
            ],
          ),
          verticalSpace10,
          Text(message, style: f14RegularBlack),
        ],
      ),
    );
  }
}
