import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';

class ManualTableCard extends StatelessWidget {
  final TableModel table;
  final VoidCallback onTap;
  final double? width;

  const ManualTableCard({
    super.key,
    required this.table,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = OrderStatusX.tableStatusColor(table.status ?? '');

    return HoverWidget(
      onTap: onTap,
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered
              ? (Matrix4.identity()..translate(0.0, -5.0, 0.0))
              : Matrix4.identity(),
          width: width ?? 200,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHovered ? statusColor : statusColor.withOpacity(0.25),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? statusColor.withOpacity(0.25)
                    : statusColor.withOpacity(0.12),
                blurRadius: isHovered ? 20 : 16,
                offset: isHovered ? const Offset(0, 10) : const Offset(0, 6),
                spreadRadius: isHovered ? 2 : 0,
              ),
              BoxShadow(
                color: AppColors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Top accent bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                ),
              ),
              // Main content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    verticalSpace4,
                    Text(
                      table.tableNumber!.capitalizeFirstLetter(),
                      style: f20BoldBlack,
                    ),
                    verticalSpace8,
                    Icon(Icons.table_restaurant,
                        size: 45, color: statusColor.withOpacity(0.7)),
                    verticalSpace8,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${AppStrings.cap.tr} :", style: f12BoldGrey),
                              Text("${AppStrings.loc.tr} :", style: f12BoldGrey),
                            ],
                          ),
                          horizontalSpace5,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${table.capacity.toString()} ${table.capacity! > 1 ? AppStrings.seats.tr : AppStrings.seat.tr}",
                                  maxLines: 1,
                                  style: f12RegularGrey,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(table.location.toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: f12RegularGrey)
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    verticalSpace4,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
