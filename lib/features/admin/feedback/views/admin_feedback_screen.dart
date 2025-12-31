import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/core/models/response_model/user_feedback_response.dart/UserFeedbackResponse.dart'
    as feedback_model;
import 'package:intl/intl.dart';

class AdminFeedbackScreen extends GetView<AdminFeedbackController> {
  const AdminFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminFeedbackController());

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Column(
            children: [
              _buildStatsHeader(),
              Expanded(
                child: Obx(() {
                  if (controller.loading.value) {
                    return _buildLoadingState();
                  }

                  if (controller.feedbackList.isEmpty) {
                    return _buildEmptyState();
                  }

                  return RefreshIndicator(
                    onRefresh: controller.getUserFeedback,
                    color: AppColors.indigo500,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: controller.feedbackList.length,
                      itemBuilder: (context, index) {
                        final feedback = controller.feedbackList[index];
                        return _buildFeedbackCard(feedback, index);
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
          _buildPaginationControls(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.slate100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF1E293B), size: 18),
          onPressed: () => Get.back(),
        ),
      ),
      title: const Text(
        AppStrings.customerFeedback,
        style: f20BoldBlack,
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.slate200,
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.indigo500.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const CircularProgressIndicator(
              color: AppColors.indigo500,
              strokeWidth: 3,
            ),
          ),
          verticalSpace20,
          const Text(
            AppStrings.loadingFeedback,
            style: f16SemiBoldGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls() {
    return Obx(() {
      if (controller.totalPage.value <= 1) return const SizedBox.shrink();

      return Positioned(
        right: 20,
        bottom: 20,
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.indigo500, AppColors.purple500],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.indigo500.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: controller.currentPage.value > 1
                      ? () {
                          controller.currentPage.value--;
                          controller.getUserFeedback();
                        }
                      : null,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: controller.currentPage.value > 1
                        ? AppColors.white
                        : AppColors.white.withOpacity(0.3),
                    size: 24,
                  ),
                ),
                horizontalSpace12,
                Text(
                  '${controller.currentPage.value}/${controller.totalPage.value}',
                  style: f16BoldWhite,
                ),
                horizontalSpace12,
                InkWell(
                  onTap:
                      controller.currentPage.value < controller.totalPage.value
                          ? () {
                              controller.currentPage.value++;
                              controller.getUserFeedback();
                            }
                          : null,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: controller.currentPage.value <
                            controller.totalPage.value
                        ? AppColors.white
                        : AppColors.white.withOpacity(0.3),
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildStatsHeader() {
    return Obx(() {
      final stats = controller.stats.value;
      final avgRating = stats?.avgOverallRating ?? 0.0;

      return Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.indigo500,
              AppColors.purple500,
              AppColors.purple600,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.indigo500.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: _buildCompactStatItem(
                  AppStrings.averageRating,
                  avgRating.toStringAsFixed(1),
                  Icons.star_rounded,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: AppColors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildCompactStatItem(
                  AppStrings.totalReviews,
                  controller.totalItem.value.toString(),
                  Icons.rate_review_rounded,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCompactStatItem(String label, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.white, size: 16),
        horizontalSpace8,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: f18BoldWhite,
            ),
            Text(
              label,
              style: f9RegularWhite,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeedbackCard(feedback_model.Feedback feedback, int index) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
    final dateStr = dateFormat.format(feedback.createdAt);

    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 400 + (index * 60)),
      tween: Tween<double>(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: AppColors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.grey100,
                    AppColors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.indigo500, AppColors.purple500],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.indigo500.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ),
                  horizontalSpace16,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feedback.user.name,
                          style: f18BoldBlack,
                        ),
                        verticalSpace4,
                        Row(
                          children: [
                            const Icon(
                              Icons.phone_android_rounded,
                              size: 14,
                              color: AppColors.grey,
                            ),
                            horizontalSpace6,
                            Text(
                              feedback.user.mobile,
                              style: f14SemiboldGrey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildOverallRatingBadge(feedback.overallRating),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.amber50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColors.amber500,
                        ),
                      ),
                      horizontalSpace10,
                      const Text(
                        AppStrings.ratings,
                        style: f16BoldBlack,
                      ),
                    ],
                  ),
                  verticalSpace16,
                  _buildRatingsGrid(feedback.ratings),
                  if (feedback.featureRequest.isNotEmpty) ...[
                    verticalSpace20,
                    _buildSection(
                      AppStrings.featureRequest.replaceAll(' (Optional)', ''),
                      feedback.featureRequest,
                      Icons.lightbulb_outline_rounded,
                      AppColors.amber500,
                    ),
                  ],
                  if (feedback.comments.isNotEmpty) ...[
                    verticalSpace20,
                    _buildSection(
                      AppStrings.comments.replaceAll(' (Optional)', ''),
                      feedback.comments,
                      Icons.chat_bubble_outline_rounded,
                      AppColors.indigo500,
                    ),
                  ],
                  verticalSpace16,
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.grey100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: AppColors.grey,
                        ),
                        horizontalSpace8,
                        Text(
                          dateStr,
                          style: f13RegularGrey,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
      String title, String content, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            horizontalSpace10,
            Text(
              title,
              style: f15BoldBlack,
            ),
          ],
        ),
        verticalSpace12,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Text(
            content,
            style: f14RegularGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildOverallRatingBadge(int rating) {
    Color bgColor;
    String label;

    if (rating >= 4) {
      bgColor = const Color(0xFF10B981);
      label = AppStrings.excellent;
    } else if (rating >= 3) {
      bgColor = const Color(0xFFF59E0B);
      label = AppStrings.good;
    } else {
      bgColor = const Color(0xFFEF4444);
      label = AppStrings.poor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bgColor, bgColor.withOpacity(0.85)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Colors.white, size: 20),
          horizontalSpace6,
          Text(
            rating.toString(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          horizontalSpace6,
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsGrid(feedback_model.Ratings ratings) {
    final items = [
      (
        AppStrings.foodQuality.replaceAll('🍽️ ', ''),
        ratings.foodQuality,
        Icons.restaurant_menu_rounded,
        const Color(0xFFEF4444)
      ),
      (
        AppStrings.foodTaste.replaceAll('😋 ', ''),
        ratings.foodTaste,
        Icons.emoji_food_beverage_rounded,
        const Color(0xFFF59E0B)
      ),
      (
        AppStrings.serviceQuality.replaceAll('🤝 ', ''),
        ratings.serviceQuality,
        Icons.room_service_rounded,
        const Color(0xFF8B5CF6)
      ),
      (
        AppStrings.cleanliness.replaceAll('✨ ', ''),
        ratings.cleanliness,
        Icons.cleaning_services_rounded,
        const Color(0xFF06B6D4)
      ),
      (
        AppStrings.valueForMoney.replaceAll('💰 ', ''),
        ratings.valueForMoney,
        Icons.attach_money_rounded,
        const Color(0xFF10B981)
      ),
      (
        AppStrings.deliverySpeed.replaceAll('⚡ ', ''),
        ratings.deliverySpeed,
        Icons.speed_rounded,
        const Color(0xFF6366F1)
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((item) {
        return _buildRatingChip(item.$1, item.$2, item.$3, item.$4);
      }).toList(),
    );
  }

  Widget _buildRatingChip(
      String label, int rating, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          horizontalSpace8,
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w600,
            ),
          ),
          horizontalSpace10,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: color,
                ),
                horizontalSpace3,
                Text(
                  rating.toString(),
                  style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6366F1).withOpacity(0.1),
                  const Color(0xFF8B5CF6).withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.rate_review_outlined,
              size: 80,
              color: const Color(0xFF6366F1).withOpacity(0.6),
            ),
          ),
          verticalSpace24,
          const Text(
            AppStrings.noFeedbackYet,
            style: f26BoldBlack,
          ),
          verticalSpace12,
          const Text(
            AppStrings.customerFeedbackWillAppearHere,
            style: f16RegularGrey,
          ),
        ],
      ),
    );
  }
}
