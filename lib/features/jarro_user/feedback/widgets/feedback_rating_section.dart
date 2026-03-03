import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/feedback/controller/feedback_controller.dart';

class FeedbackRatingSection extends StatelessWidget {
  final FeedbackController controller;
  const FeedbackRatingSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate your experience',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
          const SizedBox(height: 20),
          FeedbackRatingItem(
              label: 'Food Quality', rating: controller.foodQuality),
          const SizedBox(height: 16),
          FeedbackRatingItem(label: 'Food Taste', rating: controller.foodTaste),
          const SizedBox(height: 16),
          FeedbackRatingItem(
              label: 'Service Quality', rating: controller.serviceQuality),
          const SizedBox(height: 16),
          FeedbackRatingItem(
              label: 'Delivery Speed', rating: controller.deliverySpeed),
          const SizedBox(height: 16),
          FeedbackRatingItem(
              label: 'Cleanliness', rating: controller.cleanliness),
          const SizedBox(height: 16),
          FeedbackRatingItem(
              label: 'Value for Money', rating: controller.valueForMoney),
        ],
      ),
    );
  }
}

class FeedbackRatingItem extends StatelessWidget {
  final String label;
  final RxInt rating;
  const FeedbackRatingItem({
    super.key,
    required this.label,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.black87,
              ),
            ),
            Row(
              children: List.generate(5, (index) {
                final isSelected = rating.value > index;
                return GestureDetector(
                  onTap: () => rating.value = index + 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      isSelected ? Icons.star : Icons.star_border,
                      size: 28,
                      color: isSelected
                          ? const Color(0xFFFF6B35)
                          : AppColors.grey300,
                    ),
                  ),
                );
              }),
            ),
          ],
        ));
  }
}
