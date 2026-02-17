import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/settings/widgets/profile_picture_dialog.dart';

class CoverBannerWidget extends StatelessWidget {
  final LoginResponse loginResponse;

  const CoverBannerWidget({
    super.key,
    required this.loginResponse,
  });

  @override
  Widget build(BuildContext context) {
    final socketService = Get.find<AdminSocketService>();
    final isMobile = Helpers.isMobile;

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
      child: Obx(() {
        final restaurant = Get.find<AuthController>().restaurant.value;
        final user = Get.find<AuthController>().user.value;

        return Stack(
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
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => const ProfilePictureDialog(),
                    ),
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
                          child: Builder(
                            builder: (context) {
                              final logoUrl = restaurant?.logoUrl;
                              if (logoUrl != null && logoUrl.isNotEmpty) {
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
                                  restaurant?.name?.isNotEmpty == true
                                      ? restaurant!.name![0].toUpperCase()
                                      : '',
                                  style: TextStyle(
                                    fontSize: isMobile ? 32 : 48,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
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

                  // Restaurant Info
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          restaurant?.name?.toUpperCase() ?? '',
                          style: isMobile ? f18BoldWhite : f30BoldWhite,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                        SizedBox(height: isMobile ? 4 : 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 10 : 16,
                            vertical: isMobile ? 4 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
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
                                user?.role?.toUpperCase() ?? "",
                                style: isMobile
                                    ? f12SemiboldWhite.copyWith(
                                        color: socketService.isConnected()
                                            ? AppColors.green
                                            : AppColors.red,
                                      )
                                    : f14SemiboldWhite.copyWith(
                                        color: socketService.isConnected()
                                            ? AppColors.green
                                            : AppColors.red,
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
            ),
          ],
        );
      }),
    );
  }
}
