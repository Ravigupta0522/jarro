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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? 200,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: statusColor.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: statusColor.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: 0,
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
                    table.tableNumber ?? "Table",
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
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Cap :", style: f12BoldGrey),
                            Text("Loc :", style: f12BoldGrey),
                          ],
                        ),
                        horizontalSpace5,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${table.capacity.toString()} ${table.capacity! > 1 ? "Seats" : "Seat"}",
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
      ),
    );
  }
}
