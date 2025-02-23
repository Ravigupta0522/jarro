import '../../../../core/helpers/exports.dart';

class DashboardTopWidget extends StatelessWidget {
  const DashboardTopWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      color: AppColors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            AppStrings.dashboard,
            style: f16BoldBoldGrey,
          ),
          CircleAvatar(
            child: Assets.svg.notification.svg(),
          )
        ],
      ),
    );
  }
}
