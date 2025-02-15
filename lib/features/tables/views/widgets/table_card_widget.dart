import '../../../../core/helpers/exports.dart';

class TableCardWidget extends StatelessWidget {
  final String tableName;
  final String status;
  final Color statusColor;
  final String capacity;
  final String location;

  const TableCardWidget({
    super.key,
    required this.tableName,
    required this.status,
    required this.statusColor,
    required this.capacity,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                tableName,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                      color: statusColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text("Capacity: $capacity", style: f14RegularGrey),
          Text("Location: $location", style: f14RegularGrey),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: AppColors.grey),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: AppColors.grey),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
