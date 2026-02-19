import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';
import 'controller/feedback_controller.dart';

class FeedbackScreen extends GetView<FeedbackController> {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    _initController();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.white,
        appBar: const UserAppBarWithDrawer(
          showBackButton: true,
          title: 'Rate your order',
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverallRating(),
              const Divider(height: 1, thickness: 8, color: Color(0xFFF5F5F5)),
              _buildRatingSection(),
              const Divider(height: 1, thickness: 8, color: Color(0xFFF5F5F5)),
              _buildFeedbackSection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
        bottomNavigationBar: _buildSubmitButton(),
      ),
    );
  }

  void _initController() {
    if (!Get.isRegistered<FeedbackController>()) {
      Get.lazyPut(() => FeedbackController());
    }
  }

  Widget _buildOverallRating() {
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

  Widget _buildRatingSection() {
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
          _buildRatingItem('Food Quality', controller.foodQuality),
          const SizedBox(height: 16),
          _buildRatingItem('Food Taste', controller.foodTaste),
          const SizedBox(height: 16),
          _buildRatingItem('Service Quality', controller.serviceQuality),
          const SizedBox(height: 16),
          _buildRatingItem('Delivery Speed', controller.deliverySpeed),
          const SizedBox(height: 16),
          _buildRatingItem('Cleanliness', controller.cleanliness),
          const SizedBox(height: 16),
          _buildRatingItem('Value for Money', controller.valueForMoney),
        ],
      ),
    );
  }

  Widget _buildRatingItem(String label, RxInt rating) {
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

  Widget _buildFeedbackSection() {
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
          TextField(
            controller: controller.featureRequestController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Any suggestions or feature requests?',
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
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller.commentsController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Tell us more about your experience...',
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
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: controller.submitFeedback,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'SUBMIT FEEDBACK',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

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
}
