import '../../../../../core/helpers/exports.dart';
import '../../../../../core/models/response_model/auth/login_response.dart';

class ActiveSubscriptionScreen extends StatelessWidget {
  final Subscription subscription;

  const ActiveSubscriptionScreen({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) {
    final isActive =
        subscription.status?.toLowerCase() == AppStrings.active.toLowerCase();

    final now = DateTime.now();
    String remaining = "";
    if (subscription.endDate != null && subscription.endDate!.isAfter(now)) {
      final diff = subscription.endDate!.difference(now);
      remaining = "${diff.inDays} days left";
    } else if (subscription.endDate != null) {
      remaining = AppStrings.expired;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.currentSubscription,
          style: f20BoldBlack.copyWith(color: AppColors.primary),
        ),
        verticalSpace20,
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.10),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.workspace_premium,
                      color: AppColors.accentPurple, size: 28),
                  horizontalSpace10,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subscription.type?.toUpperCase() ??
                              AppStrings.unknownPlan,
                          style: f20BoldBlack.copyWith(
                              color: AppColors.accentPurple),
                        ),
                        verticalSpace5,
                        Text(
                          remaining,
                          style: f14RegularGrey,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.successGreen.withOpacity(0.2)
                          : AppColors.dangerRed.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      subscription.status?.toUpperCase() ?? '',
                      style: f12SemiboldBlack.copyWith(
                        color: isActive
                            ? AppColors.successGreen
                            : AppColors.dangerRed,
                      ),
                    ),
                  ),
                ],
              ),
              verticalSpace16,
              _subscriptionDateRow(
                  Icons.date_range, AppStrings.start, subscription.startDate),
              verticalSpace10,
              _subscriptionDateRow(
                  Icons.event_busy, AppStrings.end, subscription.endDate),
              verticalSpace20,
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: AppStrings.renewUpgradeButton,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _subscriptionDateRow(IconData icon, String label, DateTime? date) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        horizontalSpace10,
        Expanded(
          child: Text(
            "$label: ${date != null ? Helpers.format(date) : ''}",
            style: f14RegularBlack,
          ),
        ),
      ],
    );
  }
}
