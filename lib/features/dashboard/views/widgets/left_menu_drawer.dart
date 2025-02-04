import 'package:vfoods/features/dashboard/dashboard_controller.dart';

import '../../../../core/helpers/exports.dart';

class LeftMenuDrawer extends GetWidget<DashboardController> {
  const LeftMenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.teal),
      width: 250,
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.home),
              Expanded(
                child: Text(
                  "data",
                  style: f16BoldBoldGrey,
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
