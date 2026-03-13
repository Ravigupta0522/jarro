import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class OrderTrendWidget extends StatelessWidget {
  final List<dynamic> timeSeries;
  final List<dynamic> statusDistribution;

  const OrderTrendWidget({
    super.key,
    required this.timeSeries,
    required this.statusDistribution,
  });

  @override
  Widget build(BuildContext context) {
    // Group orders by date
    final Map<String, Map<String, dynamic>> groupedData = {};

    for (var item in timeSeries) {
      final date = item.id?.date;
      final status = item.id?.status ?? AppStrings.unknown.tr;
      final count = item.count ?? 0;

      if (date != null) {
        final key = '${date.year}-${date.month}-${date.day}';
        groupedData[key] ??= {AppStrings.keyDay.tr: date.day ?? 0};
        groupedData[key]![status] = count;
      }
    }

    // Convert to sorted list and take last 14 days
    final sortedDates = groupedData.keys.toList()..sort();
    final displayDates = sortedDates.length > 14
        ? sortedDates.sublist(sortedDates.length - 14)
        : sortedDates;

    // Calculate max total orders for scaling
    int maxOrders = 0;
    for (var dateKey in displayDates) {
      final data = groupedData[dateKey]!;
      final total = (data['delivered'] ?? 0) +
          (data['completed'] ?? 0) +
          (data['pending'] ?? 0) +
          (data['preparing'] ?? 0);
      if (total > maxOrders) maxOrders = total;
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.package,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.orderTrends.tr,
                    style: f14BoldBlack,
                  ),
                ],
              ),
              if (statusDistribution.isNotEmpty)
                Row(
                  children: statusDistribution.map<Widget>((status) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getStatusColor(status.id ?? ''),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatStatus(status.id ?? ''),
                            style: f10SemiboldGrey,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Order Count Chart
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: displayDates.map<Widget>((dateKey) {
                final data = groupedData[dateKey]!;
                final day = data[AppStrings.keyDay.tr] ?? 0;
                final delivered = data[AppStrings.keyDelivered.tr] ?? 0;
                final completed = data[AppStrings.keyCompleted.tr] ?? 0;
                final pending = data[AppStrings.keyPending.tr] ?? 0;
                final preparing = data[AppStrings.keyPreparing.tr] ?? 0;
                final total = delivered + completed + pending + preparing;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (total > 0)
                          Text(
                            '$total',
                            style: f10SemiboldGrey,
                          ),
                        const SizedBox(height: 4),
                        // Stacked bar
                        Container(
                          width: double.infinity,
                          height: maxOrders > 0 ? (total / maxOrders) * 140 : 0,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (preparing > 0)
                                Container(
                                  height: (preparing / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor(
                                      AppStrings.keyPreparing.tr),
                                ),
                              if (pending > 0)
                                Container(
                                  height: (pending / total) *
                                      (total / maxOrders) *
                                      140,
                                  color:
                                      _getStatusColor(AppStrings.keyPending.tr),
                                ),
                              if (completed > 0)
                                Container(
                                  height: (completed / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor(
                                      AppStrings.keyCompleted.tr),
                                ),
                              if (delivered > 0)
                                Container(
                                  height: (delivered / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor(
                                      AppStrings.keyDelivered.tr),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$day',
                          style: f10SemiboldGrey,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatStatus(String status) {
    final formatted = status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(AppStrings.space.tr);
    // Shorten common statuses
    if (formatted == AppStrings.preparing.tr) return AppStrings.prep.tr;
    if (formatted == AppStrings.completed.tr) return AppStrings.done.tr;
    return formatted;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'preparing':
        return const Color(0xFF3B82F6);
      case 'ready':
        return const Color(0xFF10B981);
      case 'completed':
        return const Color(0xFF059669);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }
}
