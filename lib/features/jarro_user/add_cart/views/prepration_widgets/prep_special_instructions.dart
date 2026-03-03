import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_card.dart';

class PrepSpecialInstructions extends StatelessWidget {
  final String specialInstructions;

  const PrepSpecialInstructions({
    super.key,
    required this.specialInstructions,
  });

  @override
  Widget build(BuildContext context) {
    if (specialInstructions.trim().isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        prepCard(
          color: Colors.yellow.shade50,
          border: Border.all(color: Colors.yellow.shade200),
          child: Row(
            children: [
              const Icon(Icons.notes, color: AppColors.orange),
              horizontalSpace15,
              Expanded(
                child: Text(specialInstructions, style: f15RegularBlack),
              ),
            ],
          ),
        ),
        verticalSpace20,
      ],
    );
  }
}
