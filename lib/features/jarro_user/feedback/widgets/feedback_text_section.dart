import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/feedback/controller/feedback_controller.dart';

class FeedbackTextSection extends StatelessWidget {
  final FeedbackController controller;
  const FeedbackTextSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Share your feedback',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _FeedbackTextField(
            controller: controller.featureRequestController,
            hintText: 'Any suggestions or feature requests?',
          ),
          const SizedBox(height: 16),
          _FeedbackTextField(
            controller: controller.commentsController,
            hintText: 'Tell us more about your experience...',
            maxLines: 4,
          ),
        ],
      ),
    );
  }
}

class _FeedbackTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  const _FeedbackTextField({
    required this.controller,
    required this.hintText,
    this.maxLines = 3,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: AppColors.grey400,
          fontSize: 14,
        ),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }
}
