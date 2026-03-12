import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/views/widgets/image_picker.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';

class ProfilePictureDialog extends StatelessWidget {
  const ProfilePictureDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminProfileController>();

    // Reset selected images when opening dialog
    controller.selectedLogo.clear();

    // Initialize existing logo URLs
    controller.existingLogoUrls.clear();
    if (controller.logoUrl.value.isNotEmpty) {
      controller.existingLogoUrls.add(controller.logoUrl.value);
    }

    return Dialog(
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.updateProfileLogo.tr, style: f20BoldBlack),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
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
                  child: Obx(() {
                    final _ = controller.existingLogoUrls.length;
                    // ignore: non_constant_identifier_names
                    final __ = controller.selectedLogo.length;

                    return CustomImagePicker(
                      existingImageUrls: controller.existingLogoUrls,
                      selectedImages: controller.selectedLogo,
                      onImagesChanged: (newImages) {
                        controller.selectedLogo.assignAll(newImages);
                      },
                      title: AppStrings.profileLogo.tr,
                      pickerHeight: 50,
                      isSingleSelection: true,
                    );
                  }),
                ),
              ),

              verticalSpace25,
              const Divider(height: 1),
              verticalSpace20,

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      onPressed: () async {
                        // If both existing and selected are empty, user removed the logo
                        if (controller.existingLogoUrls.isEmpty &&
                            controller.selectedLogo.isEmpty) {
                          controller.logoUrl.value = '';
                          Navigator.pop(context);
                          return;
                        }

                        // If no new image selected, just close
                        if (controller.selectedLogo.isEmpty) {
                          Navigator.pop(context);
                          return;
                        }

                        // Upload the logo - this will show loading, upload, and dismiss loading
                        try {
                          await controller.uploadLogo();
                          // After successful upload, close the dialog
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        } catch (e) {
                          // Error is already handled in uploadLogo()
                          // Dialog stays open so user can retry
                        }
                      },
                      text: AppStrings.saveLogo.tr,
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
