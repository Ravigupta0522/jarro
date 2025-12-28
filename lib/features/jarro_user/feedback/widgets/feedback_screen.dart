import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vfoods/core/helpers/exports.dart';
import '../feedback_controller.dart';

class FeedbackScreen extends GetView<FeedbackController> {
  final String? orderId;
  final String? restaurantId;

  const FeedbackScreen({
    Key? key,
    this.orderId,
    this.restaurantId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize controller only once using Get.lazyPut
    if (!Get.isRegistered<FeedbackController>()) {
      Get.lazyPut(() => FeedbackController());
    }

    // Set order details after controller is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<FeedbackController>()) {
        controller.setOrderDetails(
          orderId: orderId,
          restaurantId: restaurantId,
        );
      }
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667EEA),
              Color(0xFF764BA2),
              Color(0xFFF093FB),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(top: 16),
                  decoration: BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Obx(() => controller.isSubmitted.value
                      ? _buildSuccessView()
                      : _buildFeedbackForm()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child:
                  Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share Feedback',
                  style: f22BoldWhite,
                ),
                Text(
                  'Your opinion matters to us',
                  style: f13RegularWhite,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackForm() {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          verticalSpace20,
          _buildUserInfoSection(),
          verticalSpace20,
          _buildRatingsSection(),
          verticalSpace20,
          _buildAdditionalFeedback(),
          verticalSpace30,
          _buildSubmitButton(),
          verticalSpace20,
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF667EEA).withOpacity(0.4),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              Icons.rate_review_rounded,
              size: 52,
              color: Colors.white,
            ),
          ),
          verticalSpace20,
          Text(
            'Rate Your Experience',
            style: f26BoldBlack,
          ),
          verticalSpace8,
          Text(
            'Help us improve our service',
            style: f15RegularGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildSectionTitle(
                  'Your Information', Icons.person_outline_rounded),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        size: 14, color: Color(0xFF10B981)),
                    SizedBox(width: 4),
                    Text(
                      'Auto-filled',
                      style: f12SemiboldGreen,
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpace20,
          _buildTextField(
            controller: controller.nameController,
            label: 'Full Name',
            hint: 'Enter your name',
            icon: Icons.person_rounded,
            readOnly: true,
          ),
          verticalSpace16,
          _buildTextField(
            controller: controller.mobileController,
            label: 'Mobile Number',
            hint: '10-digit mobile number',
            icon: Icons.phone_rounded,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            readOnly: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Rate Categories', Icons.star_rounded),
          verticalSpace20,
          Obx(() =>
              _buildRatingItem('🍽️ Food Quality', controller.foodQuality)),
          _buildDivider(),
          Obx(() => _buildRatingItem('😋 Food Taste', controller.foodTaste)),
          _buildDivider(),
          Obx(() => _buildRatingItem(
              '🤝 Service Quality', controller.serviceQuality)),
          _buildDivider(),
          Obx(() => _buildRatingItem('✨ Cleanliness', controller.cleanliness)),
          _buildDivider(),
          Obx(() =>
              _buildRatingItem('💰 Value for Money', controller.valueForMoney)),
          _buildDivider(),
          Obx(() =>
              _buildRatingItem('⚡ Delivery Speed', controller.deliverySpeed)),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Color(0xFFFBBF24), width: 2),
            ),
            child: Obx(() => _buildRatingItem(
                  '⭐ Overall Rating',
                  controller.overallRating,
                  isOverall: true,
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(color: Color(0xFFE2E8F0), thickness: 1),
    );
  }

  Widget _buildRatingItem(
    String label,
    RxInt rating, {
    bool isOverall = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: isOverall ? 17 : 15,
                  fontWeight: isOverall ? FontWeight.bold : FontWeight.w600,
                  color: isOverall ? Color(0xFF92400E) : Color(0xFF334155),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isOverall
                    ? Color(0xFFFBBF24)
                    : Color(0xFF667EEA).withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${rating.value}/5',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isOverall ? Color(0xFF92400E) : Color(0xFF667EEA),
                ),
              ),
            ),
          ],
        ),
        verticalSpace12,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return GestureDetector(
              onTap: () => rating.value = index + 1,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                margin: EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  rating.value > index
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: isOverall ? 38 : 34,
                  color: rating.value > index
                      ? Color(0xFFFBBF24)
                      : Color(0xFFCBD5E1),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildAdditionalFeedback() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              'Additional Feedback', Icons.chat_bubble_outline_rounded),
          verticalSpace20,
          _buildTextField(
            controller: controller.featureRequestController,
            label: 'Feature Request (Optional)',
            hint: 'Any features you\'d like to see?',
            icon: Icons.lightbulb_outline_rounded,
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: controller.commentsController,
            label: 'Comments (Optional)',
            hint: 'Share your thoughts with us...',
            icon: Icons.edit_note_rounded,
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int? maxLength,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: f14SemiboldBlack,
        ),
        verticalSpace10,
        Container(
          decoration: BoxDecoration(
            color: readOnly ? Color(0xFFE2E8F0) : Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: readOnly ? Color(0xFFCBD5E1) : Color(0xFFE2E8F0),
              width: 1.5,
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            maxLines: maxLines,
            readOnly: readOnly,
            enabled: !readOnly,
            style: TextStyle(
              fontSize: 15,
              color: readOnly ? Color(0xFF64748B) : Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
              prefixIcon: Icon(
                icon,
                color: readOnly ? Color(0xFF94A3B8) : Color(0xFF667EEA),
                size: 22,
              ),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF667EEA).withOpacity(0.15),
                Color(0xFF764BA2).withOpacity(0.15)
              ],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Color(0xFF667EEA), size: 22),
        ),
        SizedBox(width: 12),
        Text(
          title,
          style: f18BoldBlack,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() => Container(
          width: double.infinity,
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF667EEA).withOpacity(0.4),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: controller.isLoading.value
                ? null
                : () => controller.submitFeedback(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: controller.isLoading.value
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Submitting...',
                        style: f16BoldWhite,
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.send_rounded, size: 20, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        'Submit Feedback',
                        style: f16BoldWhite,
                      ),
                    ],
                  ),
          ),
        ));
  }

  Widget _buildSuccessView() {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              verticalSpace20,
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF10B981).withOpacity(0.5),
                            blurRadius: 40,
                            offset: Offset(0, 20),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 70,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              verticalSpace30,
              Text(
                'Thank You!',
                style: f36BoldBlack,
              ),
              verticalSpace12,
              Text(
                'Your feedback has been submitted\nsuccessfully.',
                textAlign: TextAlign.center,
                style: f16SemiBoldGrey,
              ),
              verticalSpace30,
              Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF667EEA).withOpacity(0.4),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () => controller.resetForm(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Submit Another Feedback',
                    style: f16BoldWhite,
                  ),
                ),
              ),
              verticalSpace12,
              TextButton(
                onPressed: () => Get.back(),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: Text(
                  'Go Back',
                  style: f16SemiBoldGrey,
                ),
              ),
              verticalSpace20,
            ],
          ),
        ),
      ),
    );
  }
}
