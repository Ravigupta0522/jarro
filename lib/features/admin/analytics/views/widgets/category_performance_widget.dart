import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class CategoryPerformanceWidget extends StatelessWidget {
  final List<dynamic> categories;
  final String Function(double) formatNumber;

  const CategoryPerformanceWidget({
    super.key,
    required this.categories,
    required this.formatNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.barChart3, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                AppStrings.categoryPerformance,
                style: f14BoldBlack,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...categories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(categories.indexOf(category)),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      category.categoryName ?? AppStrings.unknown,
                      style: f12SemiboldBlack,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${AppStrings.sold}: ',
                        style: f10SemiboldGrey,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${category.totalQuantity ?? 0}',
                          style: f11SemiboldPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Text(
                        '${AppStrings.revenue}: ',
                        style: f10SemiboldGrey,
                      ),
                      Text(
                        '₹${formatNumber((category.totalRevenue ?? 0).toDouble())}',
                        style: f12SemiboldPrimary,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _getCategoryColor(int index) {
    final colors = [
      const Color(0xFF667EEA),
      const Color(0xFF11998E),
      const Color(0xFFFF6B6B),
      const Color(0xFFFF9A56),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
    ];
    return colors[index % colors.length];
  }
}
