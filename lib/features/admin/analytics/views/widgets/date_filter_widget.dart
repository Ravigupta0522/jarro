import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DateFilterWidget extends StatelessWidget {
  final DateTimeRange? dateRange;
  final Function(DateTimeRange) onDateRangeChanged;

  const DateFilterWidget({
    super.key,
    required this.dateRange,
    required this.onDateRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (dateRange == null) return const SizedBox();

    final start = DateFormat('MMM d').format(dateRange!.start);
    final end = DateFormat('MMM d').format(dateRange!.end);

    return HoverWidget(
      onTap: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          initialDateRange: dateRange,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.primary,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onDateRangeChanged(picked);
        }
      },
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: isHovered
              ? (Matrix4.identity()..scale(1.05))
              : Matrix4.identity(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.black.withOpacity(0.08),
                blurRadius: isHovered ? 16 : 12,
                offset: isHovered ? const Offset(0, 6) : const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.calendar,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                "$start - $end",
                style: f13SemiBoldPrimary,
              ),
            ],
          ),
        );
      },
    );
  }
}
