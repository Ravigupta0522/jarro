import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/core/models/response_model/user_feedback/user_feedback_response.dart'
    as feedback_model;
import 'package:intl/intl.dart';

class AdminFeedbackWidgets extends GetView<AdminFeedbackController> {
  const AdminFeedbackWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            if (Helpers.isDesktop)
              const AdminHeaderWidget(showBackButton: false),
            Expanded(
              child: Column(
                children: [
                  _buildStatsOverview(),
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
                        color: AppColors.primary,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                          itemCount: controller.feedbackList.length,
                          separatorBuilder: (_, __) => verticalSpace20,
                          itemBuilder: (context, index) {
                            final feedback = controller.feedbackList[index];
                            return _buildFeedbackCard(feedback, index);
                          },
                        ),
                      );
                    }),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Obx(() {
                      return CommonPaginationWidget(
                        totalPage: controller.totalPage.value,
                        currentPage: controller.currentPage.value,
                        totalItem: controller.totalItem.value,
                        onPageChanged: (page) {
                          controller.currentPage.value = page;
                          controller.getUserFeedback();
                        },
                      );
                    }),
                  ),
                  verticalSpace10,
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatsOverview() {
    return Obx(() {
      final stats = controller.stats.value;
      final avgRating = stats?.avgOverallRating ?? 0.0;

      return Container(
        margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: AppColors.grey200),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                AppStrings.averageRating.tr,
                avgRating.toStringAsFixed(1),
                Icons.star_rounded,
                const Color(0xFFF59E0B),
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppColors.grey200,
            ),
            Expanded(
              child: _buildStatItem(
                AppStrings.totalReviews.tr,
                controller.totalItem.value.toString(),
                Icons.mark_chat_unread_rounded,
                AppColors.primary,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        horizontalSpace16,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: f24BoldBlack.copyWith(height: 1),
            ),
            verticalSpace4,
            Text(
              label,
              style: f14RegularGrey,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeedbackCard(feedback_model.Feedback feedback, int index) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
    final dateStr = feedback.createdAt != null
        ? dateFormat.format(feedback.createdAt!)
        : AppStrings.unknownDate.tr;

    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 300 + (index * 50)),
      tween: Tween<double>(begin: 0, end: 1),
      curve: Curves.easeOutQuart,
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: AppColors.grey200),
        ),
        child: Column(
          children: [
            // Card Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      (feedback.user?.name != null &&
                              feedback.user!.name!.isNotEmpty)
                          ? feedback.user!.name![0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  horizontalSpace12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feedback.user?.name ?? AppStrings.unknownUser.tr,
                          style: f16BoldBlack,
                        ),
                        verticalSpace4,
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 12,
                              color: AppColors.grey600,
                            ),
                            horizontalSpace4,
                            Text(
                              dateStr,
                              style: f12RegularGrey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildOverallRatingBadge(feedback.overallRating ?? 0),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.grey200),
            // Card Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (feedback.ratings != null)
                    _buildRatingsGrid(feedback.ratings!),
                  if (feedback.featureRequest?.isNotEmpty ?? false) ...[
                    verticalSpace16,
                    _buildContentSection(
                      AppStrings.featureRequest.tr,
                      feedback.featureRequest ?? '',
                      Icons.lightbulb_outline_rounded,
                      Colors.amber[700]!,
                    ),
                  ],
                  if (feedback.comments?.isNotEmpty ?? false) ...[
                    verticalSpace16,
                    _buildContentSection(
                      AppStrings.comments.tr,
                      feedback.comments ?? '',
                      Icons.chat_bubble_outline_rounded,
                      AppColors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentSection(
      String title, String content, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              horizontalSpace8,
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          verticalSpace8,
          Text(
            content,
            style: f14RegularGrey.copyWith(color: AppColors.grey800),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallRatingBadge(int rating) {
    Color color;
    if (rating >= 4) {
      color = const Color(0xFF10B981);
    } else if (rating >= 3) {
      color = const Color(0xFFF59E0B);
    } else {
      color = const Color(0xFFEF4444);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: color),
          horizontalSpace4,
          Text(
            '$rating.0',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsGrid(feedback_model.Ratings ratings) {
    final items = [
      (
        AppStrings.foodQuality.tr,
        ratings.foodQuality ?? 0,
        Icons.restaurant_menu_rounded
      ),
      (
        AppStrings.foodTaste.tr,
        ratings.foodTaste ?? 0,
        Icons.emoji_food_beverage_rounded
      ),
      (
        AppStrings.serviceQuality.tr,
        ratings.serviceQuality ?? 0,
        Icons.room_service_rounded
      ),
      (
        AppStrings.cleanliness.tr,
        ratings.cleanliness ?? 0,
        Icons.cleaning_services_rounded
      ),
      (
        AppStrings.valueForMoney.tr,
        ratings.valueForMoney ?? 0,
        Icons.attach_money_rounded
      ),
      (
        AppStrings.deliverySpeed.tr,
        ratings.deliverySpeed ?? 0,
        Icons.speed_rounded
      ),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.$3, size: 14, color: AppColors.grey600),
              horizontalSpace6,
              Text(
                item.$1,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.grey600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              horizontalSpace4,
              Icon(Icons.star_rounded, size: 14, color: Colors.amber[500]),
              Text(
                item.$2.toString(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.grey800,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildEmptyState() {
    return EmptyStateWidget(
      imagePath: Assets.icons.emptyState.path,
      title: AppStrings.noFeedbackYet.tr,
      subtitle: AppStrings.customerFeedbackSubtitle.tr,
    );
  }
}
