import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/socket_service.dart';

class DashboardWidget extends GetView<DashboardController> {
  const DashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Helpers.height,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Helpers.isDesktop) const TopHeaderWidget(),
            const SizedBox(
              height: 30,
            ),
            menuButtons(),
          ],
        ),
      ),
    );
  }

  Widget menuButtons() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        alignment: WrapAlignment.start,
        children: [
          DashboardButton(
            iconPath: Assets.svg.addOrder.path,
            itemCount: "12",
            itemName: "New Orders",
            onTap: () {
              SocketService.instance.connect();
            },
          ),
          DashboardButton(
            iconPath: Assets.svg.clock.path,
            itemCount: "10",
            itemName: "Pending Orders",
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
