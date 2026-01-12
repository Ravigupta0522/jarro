import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/menu/views/widgets/image_picker.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/features/admin/settings/views/widget/customer_support.dart';

import 'widget/admin_info.dart';
import 'widget/qr_uplode_widget.dart';
import 'widget/operating_hours_widget.dart';
import 'widget/edit_profile_screen.dart';

class AdminSetting extends GetView<AdminProfileController> {
  AdminSetting({super.key});
  final AuthController authController = Get.put(AuthController());
  final AdminFeedbackController feedbackController =
      Get.put(AdminFeedbackController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (authController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = authController.user.value;
        final plan = authController.subscriptionUser.value;
        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        return Column(
          children: [
            if (Helpers.isDesktop)
              const AdminHeaderWidget(
                showBackButton: false,
              ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Cover Banner with Profile
                    _buildCoverBanner(user, context),

                    // if (Helpers.isDesktop) _buildStatsSection(),

                    // Main Content
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Helpers.isDesktop ? 40 : 16,
                        vertical: 20,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          bool isWideScreen = constraints.maxWidth > 1000;

                          if (isWideScreen) {
                            // Two column layout for desktop
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: _buildProfileInfo(user, plan, context),
                                ),
                                horizontalSpace20,
                                Expanded(
                                  flex: 3,
                                  child: _buildActionCards(),
                                ),
                              ],
                            );
                          } else {
                            // Mobile layout - only action cards
                            return _buildActionCards();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Cover Banner with Profile Avatar
  Widget _buildCoverBanner(User user, BuildContext context) {
    AdminSocketService socketService = Get.find<AdminSocketService>();
    bool isMobile = !Helpers.isDesktop;

    return Container(
      height: isMobile ? 120 : 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.9),
            AppColors.darkBlue,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles (only on desktop)
          if (!isMobile) ...[
            Positioned(
              top: -90,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
          ],

          // Profile Content
          Positioned(
            bottom: isMobile ? 15 : 30,
            left: isMobile ? 16 : 60,
            right: isMobile ? 16 : 60,
            child: Row(
              children: [
                // Profile Avatar with Edit Button
                GestureDetector(
                  onTap: () => _showProfilePictureDialog(context),
                  child: Stack(
                    children: [
                      Container(
                        padding: EdgeInsets.all(isMobile ? 2 : 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: socketService.isConnected()
                                ? AppColors.green
                                : AppColors.red,
                            width: isMobile ? 3 : 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Obx(() {
                          final logoUrl =
                              authController.restaurant.value?.logoUrl;
                          if (logoUrl != null && logoUrl.isNotEmpty) {
                            // Check if URL already has base URL (starts with http/https)
                            final imageUrl = logoUrl.startsWith('http')
                                ? logoUrl
                                : '${AppConstants.baseUrl}/$logoUrl';
                            return CircleAvatar(
                              radius: isMobile ? 40 : 50,
                              backgroundColor: AppColors.grey200,
                              backgroundImage: NetworkImage(imageUrl),
                            );
                          }
                          return CircleAvatar(
                            radius: isMobile ? 40 : 50,
                            backgroundColor: AppColors.grey600,
                            child: Text(
                              user.username?.isNotEmpty == true
                                  ? user.username![0].toUpperCase()
                                  : '',
                              style: TextStyle(
                                fontSize: isMobile ? 32 : 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }),
                      ),
                      // Edit Button
                      Positioned(
                        bottom: isMobile ? 0 : 5,
                        right: isMobile ? 0 : 5,
                        child: Container(
                          padding: EdgeInsets.all(isMobile ? 6 : 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primary.withOpacity(0.8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.edit,
                            color: AppColors.white,
                            size: isMobile ? 12 : 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: isMobile ? 12 : 24),

                // User Info
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.username?.toUpperCase() ?? '',
                        style: isMobile ? f20BoldWhite : f30BoldWhite,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      SizedBox(height: isMobile ? 4 : 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 10 : 16,
                          vertical: isMobile ? 4 : 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: isMobile ? 6 : 8,
                              height: isMobile ? 6 : 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: socketService.isConnected()
                                    ? AppColors.green
                                    : AppColors.red,
                              ),
                            ),
                            SizedBox(width: isMobile ? 6 : 8),
                            Text(
                              user.role?.toUpperCase() ?? "",
                              style: isMobile
                                  ? f12SemiboldWhite
                                  : f14SemiboldWhite,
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
        ],
      ),
    );
  }

  // // Stats Section
  // Widget _buildStatsSection() {
  //   bool isMobile = !Helpers.isDesktop;

  //   return Transform.translate(
  //     offset: Offset(0, isMobile ? -20 : -30),
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(
  //         horizontal: isMobile ? 16 : 30,
  //       ),
  //       child: LayoutBuilder(
  //         builder: (context, constraints) {
  //           int crossAxisCount = constraints.maxWidth > 1200
  //               ? 4
  //               : constraints.maxWidth > 800
  //                   ? 4
  //                   : 2;

  //           return GridView.count(
  //             shrinkWrap: true,
  //             physics: const NeverScrollableScrollPhysics(),
  //             crossAxisCount: crossAxisCount,
  //             mainAxisSpacing: isMobile ? 12 : 16,
  //             crossAxisSpacing: isMobile ? 12 : 16,
  //             childAspectRatio: isMobile ? 2.2 : 2.5,
  //             children: [
  //               // _buildStatCard(
  //               //   icon: Icons.shopping_bag_rounded,
  //               //   // title: 'Total Orders',
  //               //   // value: '1,234',
  //               //   title: '',
  //               //   value: '',
  //               //   color: AppColors.primary,
  //               // ),
  //               // _buildStatCard(
  //               //   icon: Icons.attach_money_rounded,
  //               //   // title: 'Revenue',
  //               //   // value: '₹45.2K',
  //               //   title: '',
  //               //   value: '',
  //               //   color: AppColors.green,
  //               // ),
  //               // Obx(() {
  //               //   final rating =
  //               //       feedbackController.stats.value?.avgOverallRating ?? 0.0;
  //               //   return _buildStatCard(
  //               //     icon: Icons.star_rounded,
  //               //     title: 'Rating',
  //               //     value: rating.toStringAsFixed(1),
  //               //     color: AppColors.accentOrange,
  //               //   );
  //               // }),
  //               // _buildStatCard(
  //               //   icon: Icons.people_rounded,
  //               //   // title: 'Customers',
  //               //   // value: '856',
  //               //   title: '',
  //               //   value: '', color: AppColors.accentPurple,
  //               // ),
  //             ],
  //           );
  //         },
  //       ),
  //     ),
  //   );
  // }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    bool isMobile = !Helpers.isDesktop;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: isMobile ? 20 : 28,
            ),
          ),
          SizedBox(width: isMobile ? 10 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: f12SemiboldGrey,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: isMobile ? f18BoldBlack : f24BoldBlack,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Profile Information Card
  Widget _buildProfileInfo(
    User user,
    Subscription? plan,
    BuildContext context,
  ) {
    bool isMobile = !Helpers.isDesktop;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary, width: 3.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile Information',
                style: isMobile ? f18BoldBlack : f20BoldBlack,
              ),
              IconButton(
                onPressed: () => Get.to(() => const EditProfileScreen()),
                icon: const Icon(Icons.edit_outlined),
                color: AppColors.primary,
                tooltip: 'Edit Profile',
                iconSize: isMobile ? 20 : 24,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildInfoRow(
            icon: Icons.person_rounded,
            label: 'Username',
            value: user.username?.capitalizeFirstLetter() ?? 'N/A',
          ),
          Divider(height: isMobile ? 12 : 16),
          _buildInfoRow(
            icon: Icons.badge_rounded,
            label: 'Role',
            value: user.role?.capitalizeFirstLetter() ?? 'N/A',
          ),
          Divider(height: isMobile ? 12 : 16),
          _buildInfoRow(
            icon: Icons.email_rounded,
            label: 'Email',
            value: user.email ?? 'N/A',
          ),
          Divider(height: isMobile ? 12 : 16),
          _buildInfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'Plan End Date',
            value: Helpers.format(plan?.endDate ?? DateTime.now()),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    bool isMobile = !Helpers.isDesktop;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 6 : 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: isMobile ? 16 : 18,
          ),
        ),
        SizedBox(width: isMobile ? 12 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: f12SemiboldGrey,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: isMobile ? f14BoldBlack : f16BoldBlack,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Action Cards
  Widget _buildActionCards() {
    bool isMobile = !Helpers.isDesktop;

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 600 ? 2 : 2;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: isMobile ? 12 : 20,
          crossAxisSpacing: isMobile ? 12 : 20,
          childAspectRatio: isMobile ? 2.0 : 2.5,
          children: [
            _buildActionCard(
              icon: Icons.qr_code_2_rounded,
              title: AppStrings.uploadQrAndUpiId,
              description: 'Manage payment QR codes',
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.darkBlue],
              ),
              onTap: () => Get.to(() => const QrUploadWidget()),
            ),
            _buildActionCard(
              icon: Icons.support_agent_rounded,
              title: AppStrings.customerSupport,
              description: 'Get help and support',
              gradient: const LinearGradient(
                colors: [AppColors.green, AppColors.successGreen],
              ),
              onTap: () => Get.to(() => const AdminSupportScreen()),
            ),
            _buildActionCard(
              icon: Icons.person_rounded,
              title: AppStrings.userDetails,
              description: 'View and edit profile',
              gradient: const LinearGradient(
                colors: [AppColors.accentOrange, AppColors.orange],
              ),
              onTap: () => Get.to(() => const AdminInfoWidget()),
            ),
            _buildActionCard(
              icon: Icons.access_time_rounded,
              title: 'Operating Hours',
              description: 'Set business hours & logo',
              gradient: const LinearGradient(
                colors: [AppColors.accentPurple, AppColors.purple],
              ),
              onTap: () => Get.to(() => const OperatingHoursWidget()),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String description,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    bool isMobile = !Helpers.isDesktop;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary, width: 3.0),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 12 : 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 8 : 10),
                    decoration: BoxDecoration(
                      color: gradient.colors.first.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: gradient.colors.first,
                      size: isMobile ? 24 : 32,
                    ),
                  ),
                  SizedBox(width: isMobile ? 12 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: isMobile ? f16BoldBlack : f18BoldBlack,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: f12RegularGrey,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showProfilePictureDialog(BuildContext context) {
    // Reset selected images when opening dialog
    controller.selectedLogo.clear();

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: Helpers.isDesktop ? 500 : double.infinity,
            maxHeight: Helpers.isDesktop ? 600 : 500,
          ),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: GetBuilder<AdminProfileController>(
            init: controller,
            builder: (ctrl) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.account_circle,
                        color: AppColors.white,
                        size: 28,
                      ),
                    ),
                    horizontalSpace16,
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Update Profile Logo', style: f20BoldBlack),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                      color: AppColors.grey600,
                      splashRadius: 20,
                    ),
                  ],
                ),
                verticalSpace25,
                const Divider(height: 1),
                verticalSpace25,

                // Image Picker
                Flexible(
                  child: SingleChildScrollView(
                    child: Obx(() => CustomImagePicker(
                          existingImageUrls: controller.logoUrl.value.isNotEmpty
                              ? [controller.logoUrl.value]
                              : [],
                          selectedImages: controller.selectedLogo,
                          onImagesChanged: (newImages) {
                            controller.selectedLogo.value = newImages;
                            controller.update();
                          },
                          title: 'Profile Logo',
                          pickerHeight: 50,
                          isSingleSelection: true,
                        )),
                  ),
                ),

                verticalSpace25,
                const Divider(height: 1),
                verticalSpace20,

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedActionButton(
                          height: 50,
                          label: "Cancel",
                          onPressed: () => Navigator.pop(dialogContext)),
                    ),
                    horizontalSpace12,
                    Expanded(
                        flex: 2,
                        child: PrimaryButton(
                            onPressed: () async {
                              await controller.uploadLogo();
                            },
                            text: "Save Logo")),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final authController = Get.find<AuthController>();
    final usernameController = TextEditingController(
      text: authController.user.value?.username ?? '',
    );
    final emailController = TextEditingController(
      text: authController.user.value?.email ?? '',
    );
    final mobileController = TextEditingController(
      text: authController.user.value?.mobile ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: Helpers.isDesktop ? 600 : double.infinity,
            maxHeight: Helpers.isDesktop ? 700 : 600,
          ),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                  horizontalSpace16,
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit Profile Information', style: f20BoldBlack),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      usernameController.dispose();
                      emailController.dispose();
                      mobileController.dispose();
                      Navigator.pop(dialogContext);
                    },
                    icon: const Icon(Icons.close),
                    color: AppColors.grey600,
                  ),
                ],
              ),
              verticalSpace25,
              const Divider(height: 1),
              verticalSpace25,

              // Form Fields with Logo
              Flexible(
                child: SingleChildScrollView(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Side - Logo
                      if (Helpers.isDesktop) ...[
                        SizedBox(
                          width: 200,
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () =>
                                    _showProfilePictureDialog(dialogContext),
                                child: Stack(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.primary,
                                          width: 2,
                                        ),
                                      ),
                                      child: Obx(() {
                                        final logoUrl = authController
                                            .restaurant.value?.logoUrl;
                                        if (logoUrl != null &&
                                            logoUrl.isNotEmpty) {
                                          final imageUrl = logoUrl
                                                  .startsWith('http')
                                              ? logoUrl
                                              : '${AppConstants.baseUrl}/$logoUrl';
                                          return CircleAvatar(
                                            radius: 60,
                                            backgroundColor: AppColors.grey200,
                                            backgroundImage:
                                                NetworkImage(imageUrl),
                                          );
                                        }
                                        return CircleAvatar(
                                          radius: 60,
                                          backgroundColor: AppColors.grey200,
                                          child: Text(
                                            authController.user.value?.username
                                                        ?.isNotEmpty ==
                                                    true
                                                ? authController
                                                    .user.value!.username![0]
                                                    .toUpperCase()
                                                : '',
                                            style: const TextStyle(
                                              fontSize: 40,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.primary,
                                              AppColors.primary
                                                  .withOpacity(0.8),
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          color: AppColors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpace12,
                              Text(
                                'Tap to change logo',
                                style: f12RegularGrey.copyWith(
                                  color: AppColors.primary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        horizontalSpace30,
                      ],
                      // Right Side - Form Fields
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              titleText: 'Restaurant Name',
                              hintText: 'Enter restaurant name',
                              textEditingController: usernameController,
                              prefixIcon: Icons.restaurant,
                            ),
                            verticalSpace20,
                            AppTextField(
                              titleText: AppStrings.email,
                              hintText: AppStrings.enterEmail,
                              textEditingController: emailController,
                              prefixIcon: Icons.email,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            verticalSpace20,
                            AppTextField(
                              titleText: AppStrings.mobileNumber,
                              hintText: AppStrings.enterMobileNumber,
                              textEditingController: mobileController,
                              prefixIcon: Icons.phone,
                              keyboardType: TextInputType.phone,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              verticalSpace25,
              const Divider(height: 1),
              verticalSpace20,

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedActionButton(
                      height: 50,
                      label: AppStrings.cancel,
                      onPressed: () {
                        usernameController.dispose();
                        emailController.dispose();
                        mobileController.dispose();
                        Navigator.pop(dialogContext);
                      },
                    ),
                  ),
                  horizontalSpace12,
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      onPressed: () {
                        // Validate fields
                        if (usernameController.text.trim().isEmpty) {
                          Helpers.showSnackBar('Please enter restaurant name');
                          return;
                        }
                        if (emailController.text.trim().isEmpty) {
                          Helpers.showSnackBar('Please enter email');
                          return;
                        }
                        if (mobileController.text.trim().isEmpty) {
                          Helpers.showSnackBar('Please enter mobile number');
                          return;
                        }

                        // Update user data in AuthController
                        final currentUser = authController.user.value;
                        if (currentUser != null) {
                          authController.user.value = User(
                            id: currentUser.id,
                            username: usernameController.text.trim(),
                            email: emailController.text.trim(),
                            mobile: mobileController.text.trim(),
                            role: currentUser.role,
                            createdAt: currentUser.createdAt,
                            updatedAt: DateTime.now(),
                          );
                        }

                        usernameController.dispose();
                        emailController.dispose();
                        mobileController.dispose();
                        Navigator.pop(dialogContext);
                        Helpers.showSnackBar(
                            AppStrings.yourDataSavedSuccessfully);
                      },
                      text: AppStrings.save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
