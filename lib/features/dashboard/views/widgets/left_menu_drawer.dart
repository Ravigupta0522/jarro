import 'package:vfoods/features/dashboard/dashboard_controller.dart';
import 'package:vfoods/features/dashboard/views/dashboard.dart';
import 'package:vfoods/features/product/view/product.dart';

import '../../../../core/helpers/exports.dart';

class LeftMenuDrawer extends GetWidget<DashboardController> {
  const LeftMenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.white, boxShadow: [
        BoxShadow(
          color: AppColors.black,
        )
      ]),
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 15, top: 10),
            child: Text(
              AppStrings.logo,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          iconRow(
            isSelected: true,
            Assets.svg.home.svg(),
            AppStrings.dashboard,
            () {
              Get.to(() => const DashboardScreen());
            },
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.products,
            () {
              Get.to(() => const ProductScreen());
            },
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.accounts,
            () {},
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.investments,
            () {},
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.creditcard,
            () {},
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.loans,
            () {},
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.services,
            () {},
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.myprivileges,
            () {},
          ),
          iconRow(
            Assets.svg.home.svg(),
            AppStrings.settings,
            () {},
          ),
        ],
      ),
    );
  }

  Widget iconRow(SvgPicture icon, String text, Function() onTap,
      {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: isSelected ? AppColors.primary : null,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Row(
            children: [
              icon,
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: Text(
                  text,
                  style: isSelected ? f16SemiBoldWhite : f16BoldBoldGrey,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
