import 'package:vfoods/core/helpers/exports.dart';

class PaymentInfoExpansionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final TextStyle? titleStyle;
  final List<Widget> children;
  const PaymentInfoExpansionCard({
    super.key,
    required this.icon,
    required this.title,
    this.titleStyle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: ExpansionTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: titleStyle),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: children,
      ),
    );
  }
}
