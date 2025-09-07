import '../../../../../core/helpers/exports.dart';

class DashboardButton extends StatelessWidget {
  const DashboardButton({
    super.key,
    required this.iconPath,
    required this.itemCount,
    required this.itemName,
    required this.onTap,
  });
  final String iconPath;
  final String itemCount;
  final String itemName;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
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
            SvgPicture.asset(
              iconPath,
              width: 40,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(itemCount, style: f15RegularBlack),
                Text(itemName, style: f16BoldBoldGrey)
              ],
            )
          ],
        ),
      ),
    );
  }
}
