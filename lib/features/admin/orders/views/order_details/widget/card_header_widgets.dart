// ===================== COMMON =====================
import '../../../../../../core/helpers/exports.dart';

Widget card({required Widget child}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.grey200),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
        ),
      ],
    ),
    child: child,
  );
}

Widget infoCard(
    {required IconData icon, required String title, required String subtitle}) {
  final isMobile = Helpers.isMobile;
  return Container(
    padding: EdgeInsets.all(isMobile ? 8 : 12),
    decoration: BoxDecoration(
      color: AppColors.grey100,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: isMobile ? 14 : 18,
          backgroundColor: AppColors.primary,
          child: Icon(icon, color: AppColors.white, size: isMobile ? 16 : 20),
        ),
        SizedBox(width: isMobile ? 8 : 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              verticalSpace4,
              Text(
                title,
                style: isMobile ? f12BoldBlack : f14BoldBlack,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: isMobile ? f10RegularGrey : f12BoldGrey,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ===================== TABLE HEADER =====================
class Header extends StatelessWidget {
  final String text;
  final bool center;
  final bool end;

  const Header(this.text, {super.key, this.center = false, this.end = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: center
          ? TextAlign.center
          : end
              ? TextAlign.end
              : TextAlign.start,
      style: f14SemiboldBlack,
    );
  }
}
