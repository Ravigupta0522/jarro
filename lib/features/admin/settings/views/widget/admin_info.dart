import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';

class AdminInfoWidget extends GetView<AuthController> {
  const AdminInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.grey100,
      appBar: Helpers.isDesktop
          ? null
          : AppBar(
              title: const Text('Profile Details'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = controller.user.value;
        final subscription = controller.subscriptionUser.value;

        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        return Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Helpers.isDesktop ? 40 : 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Mobile Layout
                    if (constraints.maxWidth < 900) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildUserCard(user),
                          const SizedBox(height: 20),
                          if (subscription != null)
                            _buildSubscriptionCard(subscription),
                        ],
                      );
                    }

                    // Desktop Layout
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildUserCard(user)),
                        const SizedBox(width: 30),
                        Expanded(child: _buildSubscriptionCard(subscription!)),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // User Profile Card
  Widget _buildUserCard(User user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.grey200,
                  child: Text(
                    user.username?.isNotEmpty == true
                        ? user.username![0].toUpperCase()
                        : '',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.username?.toUpperCase() ?? 'N/A',
                      style: f20BoldBlack,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        user.role?.toUpperCase() ?? 'N/A',
                        style: f12BoldPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 40),

          // Details
          const Text('Contact Information', style: f16BoldBlack),
          const SizedBox(height: 16),
          _buildInfoTile(
            Icons.email_rounded,
            'Email Address',
            user.email ?? 'N/A',
          ),
          const SizedBox(height: 16),
          _buildInfoTile(
            Icons.phone_rounded,
            'Mobile Number',
            user.mobile ?? 'N/A',
          ),
          const SizedBox(height: 16),
          _buildInfoTile(
            Icons.store_rounded,
            'Store ID',
            user.restaurantId ?? 'N/A',
          ),
          const Divider(height: 40),

          // Dates
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Joined On', style: f12RegularGrey),
                    const SizedBox(height: 4),
                    Text(Helpers.format(user.createdAt), style: f14BoldBlack),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last Updated', style: f12RegularGrey),
                    const SizedBox(height: 4),
                    Text(Helpers.format(user.updatedAt), style: f14BoldBlack),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Subscription Card
  Widget _buildSubscriptionCard(Subscription subscription) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subscription', style: f20BoldBlack),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green),
                ),
                child: Text(
                  subscription.status?.toUpperCase() ?? 'ACTIVE',
                  style: f12BoldGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Current plan details', style: f14RegularGrey),
          const Divider(height: 40),
          _buildInfoTile(
            Icons.workspace_premium_rounded,
            'Plan Type',
            subscription.type?.toUpperCase() ?? 'N/A',
            isHighlighted: true,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    color: AppColors.grey600, size: 20),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Duration', style: f12RegularGrey),
                    const SizedBox(height: 4),
                    Text(
                      '${Helpers.format(subscription.startDate)} - ${Helpers.format(subscription.endDate)}',
                      style: f14BoldBlack,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Reusable Info Tile
  Widget _buildInfoTile(IconData icon, String label, String value,
      {bool isHighlighted = false}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppColors.primary.withOpacity(0.1)
                : AppColors.grey100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isHighlighted ? AppColors.primary : AppColors.grey600,
            size: 22,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: f12RegularGrey),
              const SizedBox(height: 2),
              Text(value, style: f16BoldBlack),
            ],
          ),
        ),
      ],
    );
  }
}
