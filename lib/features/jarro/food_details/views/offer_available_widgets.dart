import 'package:vfoods/core/helpers/exports.dart';

class Offer {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isClaimed;

  Offer({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isClaimed = false,
  });
}

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Offer> offers = [
      Offer(
          title: 'Promo New User',
          subtitle: 'Valid for new users',
          icon: Icons.person),
      Offer(
          title: 'Free Delivery',
          subtitle: 'Free delivery max \$4',
          icon: Icons.local_shipping,
          isClaimed: true),
      Offer(
          title: 'Extra 20% OFF',
          subtitle: 'Discount 20% OFF',
          icon: Icons.percent),
      Offer(
          title: 'Special Friday',
          subtitle: 'Only for friday',
          icon: Icons.calendar_today),
      Offer(
          title: 'Promo New Menu',
          subtitle: 'Valid for new menu',
          icon: Icons.restaurant_menu),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Offers Are Available"),
        leading: const BackButton(),
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: offers.length,
        itemBuilder: (context, index) {
          final offer = offers[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(offer.icon, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: f16BoldBlack,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        offer.subtitle,
                        style: f14RegularGrey,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                offer.isClaimed
                    ? OutlinedButton(
                        onPressed: null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green,
                          side: const BorderSide(color: Colors.green),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        child: const Text(
                          'Claimed',
                          style: TextStyle(color: Colors.green),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        child: const Text(
                          'Claim',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
      backgroundColor: Colors.grey[100],
    );
  }
}
