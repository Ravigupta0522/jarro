import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/feedback/controller/feedback_controller.dart';

class FeedbackOverallRating extends StatelessWidget {
  final FeedbackController controller;
  const FeedbackOverallRating({super.key, required this.controller});

  String _getRatingText(int rating) {
    switch (rating) {
      case 5:
        return 'Excellent';
      case 4:
        return 'Very Good';
      case 3:
        return 'Good';
      case 2:
        return 'Average';
      case 1:
        return 'Poor';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.white,
      child: Column(
        children: [
          const Text(
            'How was your overall experience?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
          const SizedBox(height: 24),
          Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final isSelected = controller.overallRating.value > index;
                  return GestureDetector(
                    onTap: () => controller.overallRating.value = index + 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        isSelected ? Icons.star : Icons.star_border,
                        size: 44,
                        color: isSelected
                            ? const Color(0xFFFF6B35)
                            : AppColors.grey300,
                      ),
                    ),
                  );
                }),
              )),
          const SizedBox(height: 16),
          Obx(() => controller.overallRating.value > 0
              ? Text(
                  _getRatingText(controller.overallRating.value),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey600,
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
}
