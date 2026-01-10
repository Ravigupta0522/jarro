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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? 180,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getBorderColor(table.status),
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              spreadRadius: 1,
              blurRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Cap: ${table.capacity.toString()}",
              style: f14RegularGrey,
            ),
            const Icon(Icons.table_restaurant,
                size: 45, color: AppColors.primary),
            verticalSpace5,
            Text(
              table.tableNumber ?? "Table",
              style: f20BoldBlack,
            ),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: "Loc: ",
                    style: f14BoldGrey,
                  ),
                  TextSpan(
                    text: table.location.toString(),
                    style: f14RegularGrey,
                  ),
                ],
              ),
            ),
            verticalSpace5,
            Text(
              " ${(table.status ?? '').capitalizeFirstLetter()}",
              style: f14RegularGrey.copyWith(
                color: _getBorderColor(table.status),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBorderColor(String? status) {
    switch (status?.toLowerCase()) {
      case "available":
        return AppColors.green;
      case "occupied":
        return AppColors.red;
      case "reserved":
        return AppColors.yellow;
      default:
        return AppColors.grey.withOpacity(.3);
    }
  }
}
