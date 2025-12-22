import '../../../../../core/helpers/exports.dart';
import '../../../menu/views/widgets/image_picker.dart';
import '../../controller/admin_profile_controller.dart';

class QrUploadWidget extends GetView<AdminProfileController> {
  const QrUploadWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // -------------------- BODY --------------------

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: Center(
        child: AnimatedShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              verticalSpace20,
              _buildFormCard(),
              verticalSpace20,
              _buildQrImagePicker(),
              verticalSpace30,
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- HEADER --------------------

  Widget _buildHeader() {
    return Card(
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Helpers.isMobile ? 16 : 24,
          horizontal: 24,
        ),
        decoration: _headerDecoration(),
        child: Row(
          children: [
            _headerIcon(),
            horizontalSpace16,
            _headerText(),
          ],
        ),
      ),
    );
  }

  BoxDecoration _headerDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.primary.withOpacity(0.1),
          AppColors.primary.withOpacity(0.05),
        ],
      ),
      borderRadius: BorderRadius.circular(12),
    );
  }

  Widget _headerIcon() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.qr_code_2,
        color: AppColors.primary,
        size: 28,
      ),
    );
  }

  Widget _headerText() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.qrScreenHeader, style: f20BoldBlack),
          verticalSpace4,
          Text(
            AppStrings.qrScreenSubHeader,
            style: f12RegularGrey.copyWith(color: AppColors.grey600),
          ),
        ],
      ),
    );
  }

  // -------------------- QR PICKER --------------------

  Widget _buildQrImagePicker() {
    return SizedBox(
      width: Helpers.isDesktop ? 500 : double.infinity,
      child: CustomImagePicker(
        pickerHeight: 50,
        title: AppStrings.qrImage,
        existingImageUrls: controller.existingQrUrls,
        selectedImages: controller.selectedQrImages,
        onImagesChanged: controller.selectedQrImages.assignAll,
      ),
    );
  }

  // -------------------- FORM CARD --------------------

  Widget _buildFormCard() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Helpers.isMobile ? _mobileFields() : _desktopFields(),
        ],
      ),
    );
  }
  // -------------------- MOBILE FIELDS --------------------

  Widget _mobileFields() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        _upiField(),
        _gstNumberField(),
        _gstPercentageField(),
      ],
    );
  }

  // -------------------- DESKTOP FIELDS --------------------

  Widget _desktopFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _upiField(),
        verticalSpace20,
        Row(
          children: [
            Expanded(child: _gstNumberField()),
            Helpers.isDesktop ? horizontalSpace30 : horizontalSpace20,
            Expanded(child: _gstPercentageField()),
          ],
        ),
      ],
    );
  }

  // -------------------- TEXT FIELDS --------------------

  Widget _upiField() {
    return AppTextField(
      titleText: AppStrings.upiId,
      hintText: AppStrings.enterUpiId,
      textEditingController: controller.upiIdCtrl,
      prefixIcon: Icons.account_balance,
    );
  }

  Widget _gstNumberField() {
    return AppTextField(
      titleText: AppStrings.gstNumber,
      hintText: AppStrings.gsthint,
      textEditingController: controller.gstNumberCtrl,
      prefixIcon: Icons.receipt_long,
      keyboardType: TextInputType.text,
      textCapitalization: TextCapitalization.characters,
      textInputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
        TextInputFormatter.withFunction((oldValue, newValue) {
          return newValue.copyWith(text: newValue.text.toUpperCase());
        }),
        LengthLimitingTextInputFormatter(15),
      ],
    );
  }

  Widget _gstPercentageField() {
    return AppTextField(
      titleText: AppStrings.gstPercentage,
      hintText: '18',
      keyboardType: TextInputType.number,
      textInputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9]')),
        LengthLimitingTextInputFormatter(15),
      ],
      textEditingController: controller.gstPercentageCtrl,
      prefixIcon: Icons.percent,
    );
  }

  // -------------------- SAVE BUTTON --------------------

  Widget _buildSaveButton() {
    return PrimaryButton(
      width: Helpers.isDesktop ? 400 : double.infinity,
      text: AppStrings.saveQrAndUpi,
      onPressed: () {
        if (validate()) {
          controller.createPaymentGST();
        }
      },
    );
  }

  bool validate() {
    if (controller.upiIdCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterUpiId);
      return false;
    }
    if (controller.gstNumberCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterGstNumber);
      return false;
    }
    if (controller.gstPercentageCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterGstPercentage);
      return false;
    }
    if (controller.selectedQrImages.isEmpty) {
      Helpers.showSnackBar(AppStrings.enterQrImage);
      return false;
    }

    return true;
  }
}
