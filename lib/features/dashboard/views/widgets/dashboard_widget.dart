import 'package:vfoods/core/helpers/exports.dart';

class DashboardWidget extends GetView<DashboardController> {
  const DashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: Helpers.height,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SearchBarWidget(),
              const SizedBox(
                height: 30,
              ),
              menuButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Wrap menuButtons() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        DashboardButton(
          iconPath: Assets.svg.addOrder.path,
          itemCount: "12",
          itemName: "New Orders",
          onTap: () {},
        ),
        DashboardButton(
          iconPath: Assets.svg.clock.path,
          itemCount: "10",
          itemName: "Pending Orders",
          onTap: () {},
        ),
      ],
    );
  }
}
