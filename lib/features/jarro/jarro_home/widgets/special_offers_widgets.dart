import 'package:flutter/material.dart';
import 'package:vfoods/core/common/widgets/sizebox.dart';
import 'package:vfoods/gen/assets.gen.dart';

import '../../../../core/common/widgets/scaffold.dart';

class SpecialOffersScreen extends StatelessWidget {
  const SpecialOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final offers = [
      {
        'color': Colors.green,
        'image': Assets.icons.burger.path,
        'discount': '30%',
      },
      {
        'color': Colors.orange,
        'image': Assets.icons.burger.path,
        'discount': '15%',
      },
      {
        'color': Colors.pink,
        'image': Assets.icons.burger.path,
        'discount': '20%',
      },
      {
        'color': Colors.blue,
        'image': Assets.icons.burger.path,
        'discount': '25%',
      },
      {
        'color': Colors.green,
        'image': Assets.icons.burger.path,
        'discount': '30%',
      },
      {
        'color': Colors.orange,
        'image': Assets.icons.burger.path,
        'discount': '15%',
      },
      {
        'color': Colors.pink,
        'image': Assets.icons.burger.path,
        'discount': '20%',
      },
      {
        'color': Colors.blue,
        'image': Assets.icons.burger.path,
        'discount': '25%',
      },
    ];

    return AppScaffold(
      isUserApp: true,
      appBar: AppBar(
        title: const Text("Special Offers"),
        leading: const BackButton(),
        actions: const [
          Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ...offers.map((offer) => Column(
                  children: [
                    _bannerCard(
                      color: offer['color'] as Color,
                      image: offer['image'] as String,
                      title: offer['discount'] as String,
                      subtitle: 'DISCOUNT ONLY\nVALID FOR TODAY!',
                    ),
                    verticalSpace10,
                  ],
                )),
          ],
        ),
      ),
    );
  }
}

Widget _bannerCard({
  required String image,
  required String title,
  required String subtitle,
  required Color color,
}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side text
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
          // Right side image
          Image.asset(
            image,
            height: 100,
            fit: BoxFit.contain,
          ),
        ],
      ),
    ),
  );
}
