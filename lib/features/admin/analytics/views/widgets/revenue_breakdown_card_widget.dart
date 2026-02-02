import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class RevenueBreakdownCardWidget extends StatelessWidget {
  final dynamic revenueBreakdown;
  final String Function(double) formatNumber;

  const RevenueBreakdownCardWidget({
    super.key,
    required this.revenueBreakdown,
    required this.formatNumber,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'label': AppStrings.subtotalLabel,
        'value': (revenueBreakdown.subTotal ?? 0).toDouble(),
        'color': const Color(0xFF3B82F6),
      },
      {
        'label': AppStrings.taxesLabel,
        'value': (revenueBreakdown.taxes ?? 0).toDouble(),
        'color': const Color(0xFFEF4444),
      },
      {
        'label': AppStrings.serviceLabel,
        'value': (revenueBreakdown.serviceCharge ?? 0).toDouble(),
        'color': const Color(0xFFF59E0B),
      },
      {
        'label': AppStrings.discountLabel,
        'value': (revenueBreakdown.discount ?? 0).toDouble(),
        'color': const Color(0xFF10B981),
      },
    ];

    return Container(
      width: Helpers.isDesktop ? 320 : double.infinity,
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
              Icon(LucideIcons.pieChart, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                AppStrings.revenueBreakdown,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: item['color'] as Color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item['label'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '₹${formatNumber(item['value'] as double)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: item['color'] as Color,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
