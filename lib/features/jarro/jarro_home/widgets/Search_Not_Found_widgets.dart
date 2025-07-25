import 'package:flutter/material.dart';

import '../../../../core/common/widgets/sizebox.dart';
import '../../../../gen/assets.gen.dart';

class SearchNotFoundScreen extends StatelessWidget {
  const SearchNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Search Bar
              // 🔍 Search Field
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.grey),
                    horizontalSpace10,
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: "Search...",
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () {
                        // clear logic
                      },
                    )
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Filter Buttons
              Wrap(
                spacing: 10,
                children: const [
                  FilterChipWidget(label: 'Filter'),
                  FilterChipWidget(label: 'Sort'),
                  FilterChipWidget(label: 'Promo'),
                  FilterChipWidget(label: 'Self Pick'),
                ],
              ),
              const SizedBox(height: 40),

              // Not Found Image & Message
              Center(
                child: Column(
                  children: [
                    Image.asset(
                      Assets.icons.burger.path, // Replace with your asset
                      height: 180,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Not Found',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sorry, the keyword you entered cannot be\nfound, please check again or search with\nanother keyword.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class FilterChipWidget extends StatelessWidget {
  final String label;
  const FilterChipWidget({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.green),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        foregroundColor: Colors.green,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      onPressed: () {},
      child: Text(label),
    );
  }
}
