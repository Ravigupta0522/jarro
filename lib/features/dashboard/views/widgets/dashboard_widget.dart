import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/dashboard/dashboard_controller.dart';
import 'package:vfoods/features/dashboard/views/widgets/search_bar_widget.dart';

class DashboardWidget extends GetView<DashboardController> {
  const DashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SearchBarWidget(),
            const SizedBox(
              height: 30,
            ),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.start,
              children: [
                dashboardButtons(
                    const Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
                dashboardButtons(
                  const Icon(
                    Icons.shopping_basket_sharp,
                    size: 50,
                  ),
                  "12",
                  "New Order",
                ),
                dashboardButtons(
                    const Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Container dashboardButtons(Icon icon, String itemcount, String itemname) {
    return Container(
      height: 100,
      width: 200,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(10),
          ),
          border: Border.all(color: AppColors.primary, width: 3.0)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          icon,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(itemcount, style: f15RegularBlack),
              Text(itemname, style: f16BoldBoldGrey)
            ],
          )
        ],
      ),
    );
  }
}
