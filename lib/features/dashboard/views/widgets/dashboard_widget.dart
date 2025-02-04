import 'package:flutter/material.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/dashboard/dashboard_controller.dart';

class DashboardWidget extends GetView<DashboardController> {
  const DashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                AppStrings.title,
                style: f16BoldBoldGrey,
              ),
              SizedBox(
                width: 50,
              ),
              Expanded(child: AppTextField()),
              SizedBox(
                width: 20,
              ),
              CircleAvatar(
                // radius: 25,
                child: Icon(Icons.notification_add),
              ),
              SizedBox(
                width: 10,
              ),
              CircleAvatar(
                child: Icon(Icons.notification_add),
              ),
              SizedBox(
                width: 10,
              ),
              CircleAvatar(
                child: Icon(Icons.notification_add),
              )
            ],
          ),
          Padding(
            padding:
                const EdgeInsets.only(left: 10, right: 10, top: 30, bottom: 20),
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                DashboardButtons(
                    Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
                DashboardButtons(
                    Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
                DashboardButtons(
                    Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
                DashboardButtons(
                    Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
                DashboardButtons(
                    Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
                DashboardButtons(
                    Icon(
                      Icons.shopping_basket_sharp,
                      size: 50,
                    ),
                    "12",
                    "New Order"),
              ],
            ),
          )
        ],
      ),
    );
  }

  Container DashboardButtons(Icon icon, String itemcount, String itemname) {
    return Container(
      height: 100,
      width: 200,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.primary),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          icon,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                itemcount,
                style: TextStyle(fontSize: 30),
              ),
              Text(itemname, style: f15RegularWhite)
            ],
          )
        ],
      ),
    );
  }
}
