import '../../../../../core/helpers/exports.dart';

class DashboardButton extends StatelessWidget {
  const DashboardButton({
    super.key,
    required this.iconPath,
    this.itemCount,
    required this.itemName,
    required this.onTap,
    this.width = 200,
  });

  final String iconPath;
  final String? itemCount;
  final String itemName;
  final Function() onTap;
  final double? width; // optional width

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: Container(
        width: width ?? 150, // ✅ set width here
        height: 100,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          border: Border.all(color: AppColors.primary, width: 3.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 40,
              height: 40,
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (itemCount != null && itemCount!.isEmpty)
                    AutoSizeText(
                      itemCount ?? '',
                      style: f15RegularBlack,
                      maxLines: 1,
                      minFontSize: 10,
                      overflow: TextOverflow.ellipsis,
                    ),
                  AutoSizeText(
                    itemName,
                    style: f16BoldGrey,
                    maxLines: 1,
                    minFontSize: 8,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
