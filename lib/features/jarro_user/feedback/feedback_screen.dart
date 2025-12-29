import 'package:vfoods/core/helpers/exports.dart';
import 'controller/feedback_controller.dart';

class FeedbackScreen extends GetView<FeedbackController> {
  final String? orderId;
  final String? restaurantId;

  const FeedbackScreen({
    super.key,
    this.orderId,
    this.restaurantId,
  });

  @override
  Widget build(BuildContext context) {
    _initController();

    return Scaffold(
      body: _buildBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(child: _buildMainContent()),
            ],
          ),
        ),
      ),
    );
  }

  void _initController() {
    if (!Get.isRegistered<FeedbackController>()) {
      Get.lazyPut(() => FeedbackController());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.setOrderDetails(
        orderId: orderId,
        restaurantId: restaurantId,
      );
    });
  }

  Widget _buildBackground({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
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
      child: child,
    );
  }

  Widget _buildMainContent() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Obx(
        () => controller.isSubmitted.value
            ? _buildSuccessView()
            : _buildFeedbackForm(),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: _glassIcon(Icons.arrow_back_ios_new),
          ),
          horizontalSpace16,
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.shareFeedback, style: f22BoldWhite),
                Text(AppStrings.opinionMatters, style: f13RegularWhite),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.white.withOpacity(0.3)),
      ),
      child: Icon(icon, color: AppColors.white, size: 20),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                               FEEDBACK FORM                                 */
  /* -------------------------------------------------------------------------- */

  Widget _buildFeedbackForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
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
        ],
      ),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                                   HEADER                                    */
  /* -------------------------------------------------------------------------- */

  Widget _buildHeader() {
    return Center(
      child: Column(
        children: [
          _gradientIcon(Icons.rate_review_rounded),
          verticalSpace20,
          const Text(AppStrings.rateExperience, style: f26BoldBlack),
          verticalSpace8,
          const Text(AppStrings.helpImprove, style: f15RegularGrey),
        ],
      ),
    );
  }

  Widget _gradientIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(icon, size: 52, color: AppColors.white),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                              USER INFO SECTION                               */
  /* -------------------------------------------------------------------------- */

  Widget _buildUserInfoSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            AppStrings.yourInformation,
            Icons.person_outline_rounded,
          ),
          verticalSpace20,
          _buildTextField(
            controller: controller.nameController,
            label: AppStrings.fullName,
            hint: AppStrings.enterName,
            icon: Icons.person_rounded,
            readOnly: true,
          ),
          verticalSpace16,
          _buildTextField(
            controller: controller.mobileController,
            label: AppStrings.mobileNumber,
            hint: AppStrings.enterMobile,
            icon: Icons.phone_rounded,
            readOnly: true,
            maxLength: 10,
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                              RATINGS SECTION                                 */
  /* -------------------------------------------------------------------------- */

  Widget _buildRatingsSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            AppStrings.rateCategories,
            Icons.star_rounded,
          ),
          verticalSpace20,
          _rating(AppStrings.foodQuality, controller.foodQuality),
          _divider(),
          _rating(AppStrings.foodTaste, controller.foodTaste),
          _divider(),
          _rating(AppStrings.serviceQuality, controller.serviceQuality),
          _divider(),
          _rating(AppStrings.cleanliness, controller.cleanliness),
          _divider(),
          _rating(AppStrings.valueForMoney, controller.valueForMoney),
          _divider(),
          _rating(AppStrings.deliverySpeed, controller.deliverySpeed),
          verticalSpace16,
          _overallRating(),
        ],
      ),
    );
  }

  Widget _rating(String label, RxInt value) {
    return Obx(() => _buildRatingItem(label, value));
  }

  Widget _overallRating() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFBBF24), width: 2),
      ),
      child: Obx(
        () => _buildRatingItem(
          AppStrings.overallRating,
          controller.overallRating,
          isOverall: true,
        ),
      ),
    );
  }

  Widget _divider() => const Padding(
      padding: EdgeInsets.symmetric(vertical: 12), child: Divider());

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
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text('${rating.value}/5', style: f14SemiboldBlack),
          ],
        ),
        verticalSpace12,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return GestureDetector(
              onTap: () => rating.value = index + 1,
              child: Icon(
                rating.value > index
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: isOverall ? 38 : 34,
                color: rating.value > index
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFFCBD5E1),
              ),
            );
          }),
        ),
      ],
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                           ADDITIONAL FEEDBACK                                */
  /* -------------------------------------------------------------------------- */

  Widget _buildAdditionalFeedback() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            AppStrings.additionalFeedback,
            Icons.chat_bubble_outline_rounded,
          ),
          verticalSpace20,
          _buildTextField(
            controller: controller.featureRequestController,
            label: AppStrings.featureRequest,
            hint: AppStrings.featureHint,
            icon: Icons.lightbulb_outline_rounded,
          ),
          verticalSpace16,
          _buildTextField(
            controller: controller.commentsController,
            label: AppStrings.comments,
            hint: AppStrings.commentsHint,
            icon: Icons.edit_note_rounded,
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                               SUBMIT BUTTON                                  */
  /* -------------------------------------------------------------------------- */

  Widget _buildSubmitButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton(
          onPressed:
              controller.loading.value ? null : controller.submitFeedback,
          child: controller.loading.value
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(AppStrings.submitFeedback, style: f16BoldWhite),
        ),
      ),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                               SUCCESS VIEW                                   */
  /* -------------------------------------------------------------------------- */

  Widget _buildSuccessView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 80, color: AppColors.green),
          verticalSpace20,
          const Text(AppStrings.thankYou, style: f36BoldBlack),
          verticalSpace12,
          const Text(
            AppStrings.feedbackSubmitted,
            textAlign: TextAlign.center,
            style: f16SemiBoldGrey,
          ),
          verticalSpace30,
          ElevatedButton(
            onPressed: controller.resetForm,
            child: const Text(AppStrings.submitAnother),
          ),
        ],
      ),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                               COMMON WIDGETS                                 */
  /* -------------------------------------------------------------------------- */

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withOpacity(0.08),
            blurRadius: 20,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        horizontalSpace12,
        Text(title, style: f18BoldBlack),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool readOnly = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: f14SemiboldBlack),
        verticalSpace8,
        TextField(
          controller: controller,
          readOnly: readOnly,
          maxLines: maxLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            counterText: '',
          ),
        ),
      ],
    );
  }
}
