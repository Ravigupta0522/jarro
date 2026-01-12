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
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Update Profile Logo', style: f20BoldBlack),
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
                        onPressed: () => Navigator.pop(context)),
                  ),
                  horizontalSpace12,
                  Expanded(
                      flex: 2,
                      child: PrimaryButton(
                          onPressed: () async {
                            await controller.uploadLogo();
                            Get.close(1);
                          },
                          text: "Save Logo")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
