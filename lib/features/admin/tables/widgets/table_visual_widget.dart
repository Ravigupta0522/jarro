import 'package:vfoods/core/helpers/exports.dart';

class TableVisualWidget extends StatelessWidget {
  final int capacity;
  final String tableNumber;
  final String? status;

  TableVisualWidget({
    super.key,
    required this.capacity,
    required this.tableNumber,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color:
                OrderStatusX.tableStatusColor(status ?? AppStrings.available.tr)
                    .withOpacity(0.3),
            width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.preview.tr,
            style: f14RegularGrey,
          ),
          const SizedBox(height: 12),
          _buildTableLayout(),
          const SizedBox(height: 12),
          Text(
            tableNumber.isEmpty ? AppStrings.table.tr : tableNumber,
            style: f16BoldBlack,
          ),
          Text(
            '$capacity ${AppStrings.seats.tr.toLowerCase()}',
            style: f12RegularGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildTableLayout() {
    // Calculate chair distribution
    final chairDistribution = _calculateChairDistribution(capacity);

    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Table in center
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: OrderStatusX.tableStatusColor(
                      status ?? AppStrings.available.tr)
                  .withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: OrderStatusX.tableStatusColor(
                      status ?? AppStrings.available.tr),
                  width: 2),
            ),
            child: Center(
              child: Icon(
                Icons.table_restaurant,
                color: OrderStatusX.tableStatusColor(
                    status ?? AppStrings.available.tr),
                size: 40,
              ),
            ),
          ),
          // Chairs around table
          ..._buildChairs(chairDistribution),
        ],
      ),
    );
  }

  Map<String, int> _calculateChairDistribution(int total) {
    if (total <= 0) return {'top': 0, 'bottom': 0, 'left': 0, 'right': 0};

    if (total == 1) return {'top': 1, 'bottom': 0, 'left': 0, 'right': 0};
    if (total == 2) return {'top': 1, 'bottom': 1, 'left': 0, 'right': 0};
    if (total == 3) return {'top': 1, 'bottom': 1, 'left': 1, 'right': 0};
    if (total == 4) return {'top': 1, 'bottom': 1, 'left': 1, 'right': 1};

    // For more than 4, distribute evenly
    int perSide = total ~/ 4;
    int remainder = total % 4;

    return {
      'top': perSide + (remainder > 0 ? 1 : 0),
      'bottom': perSide + (remainder > 1 ? 1 : 0),
      'left': perSide + (remainder > 2 ? 1 : 0),
      'right': perSide,
    };
  }

  List<Widget> _buildChairs(Map<String, int> distribution) {
    List<Widget> chairs = [];

    // Top chairs
    for (int i = 0; i < distribution['top']!; i++) {
      chairs.add(_buildChair(
        position: 'top',
        index: i,
        total: distribution['top']!,
      ));
    }

    // Bottom chairs
    for (int i = 0; i < distribution['bottom']!; i++) {
      chairs.add(_buildChair(
        position: 'bottom',
        index: i,
        total: distribution['bottom']!,
      ));
    }

    // Left chairs
    for (int i = 0; i < distribution['left']!; i++) {
      chairs.add(_buildChair(
        position: 'left',
        index: i,
        total: distribution['left']!,
      ));
    }

    // Right chairs
    for (int i = 0; i < distribution['right']!; i++) {
      chairs.add(_buildChair(
        position: 'right',
        index: i,
        total: distribution['right']!,
      ));
    }

    return chairs;
  }

  Widget _buildChair({
    required String position,
    required int index,
    required int total,
  }) {
    double left = 0, top = 0;
    double rotation = 0;

    const double tableSize = 100;
    const double chairSize = 24;
    const double spacing = 30;

    switch (position) {
      case 'top':
        rotation = 0;
        left =
            100 - (total * chairSize / 2) + (index * chairSize) + (index * 8);
        top = 100 - tableSize / 2 - spacing - chairSize;
        break;
      case 'bottom':
        rotation = 3.14159; // 180 degrees
        left =
            100 - (total * chairSize / 2) + (index * chairSize) + (index * 8);
        top = 100 + tableSize / 2 + spacing;
        break;
      case 'left':
        rotation = 1.5708; // 90 degrees
        left = 100 - tableSize / 2 - spacing - chairSize;
        top = 100 - (total * chairSize / 2) + (index * chairSize) + (index * 8);
        break;
      case 'right':
        rotation = -1.5708; // -90 degrees
        left = 100 + tableSize / 2 + spacing;
        top = 100 - (total * chairSize / 2) + (index * chairSize) + (index * 8);
        break;
    }

    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: rotation,
        child: Icon(
          Icons.chair,
          color:
              OrderStatusX.tableStatusColor(status ?? AppStrings.available.tr),
          size: chairSize,
        ),
      ),
    );
  }
}
