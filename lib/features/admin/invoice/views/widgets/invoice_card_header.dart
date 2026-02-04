import 'package:vfoods/core/helpers/exports.dart';

class InvoiceCardHeader extends StatelessWidget {
  final String title;
  const InvoiceCardHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Text(title, style: f14BoldBlack),
    );
  }
}
