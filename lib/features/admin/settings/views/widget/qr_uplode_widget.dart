import '../../../../../core/helpers/exports.dart';
import '../../../menu/views/widgets/image_picker.dart';
import '../../controller/admin_profile_controller.dart';

class QrUploadWidget extends GetView<AdminProfileController> {
  const QrUploadWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;
    final contentWidth = isDesktop ? screenWidth * 0.4 : double.infinity;

    return AppScaffold(
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: AnimatedShimmer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      header(contentWidth),
                      verticalSpace30,
                      qrImagePicker(contentWidth),
                      verticalSpace20,
                      UpiTextfield(contentWidth),
                      verticalSpace30,
                      saveButton(contentWidth),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget header(double contentWidth) {
    return Center(
      child: SizedBox(
        width: Helpers.isMobile ? double.infinity : contentWidth,
        child: Card(
          color: AppColors.primary.withOpacity(0.2),
          elevation: 0,
          margin: const EdgeInsets.all(0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: Helpers.isMobile ? 12 : 20,
              horizontal: 20,
            ),
            child: const Text(
              AppStrings.qrScreenHeader,
              style: f20BoldBlack,
              textAlign: TextAlign.center,
              softWrap: true,
            ),
          ),
        ),
      ),
    );
  }

  SizedBox saveButton(double contentWidth) {
    return SizedBox(
      width: contentWidth,
      child: PrimaryButton(
        text: AppStrings.saveQrAndUpi,
        onPressed: controller.saveQr,
      ),
    );
  }

  // ignore: non_constant_identifier_names
  SizedBox UpiTextfield(double contentWidth) {
    return SizedBox(
      width: contentWidth,
      child: AppTextField(
        titleText: AppStrings.upiId,
        hintText: AppStrings.enterUpiId,
        hintStyle: f14RegularGrey.copyWith(color: AppColors.grey600),
        textEditingController: controller.upiIdCtrl,
      ),
    );
  }

  SizedBox qrImagePicker(double contentWidth) {
    return SizedBox(
      width: contentWidth,
      child: CustomImagePicker(
        pickerHeight: 80,
        title: AppStrings.qrImage,
        existingImageUrls: controller.existingQrUrls,
        selectedImages: controller.selectedQrImages,
        onImagesChanged: (newImages) {
          controller.selectedQrImages.assignAll(newImages);
        },
      ),
    );
  }
}
