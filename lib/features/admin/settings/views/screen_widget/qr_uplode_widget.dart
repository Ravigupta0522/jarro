import '../../../../../core/helpers/exports.dart';
import '../../../menu/views/widgets/image_picker.dart';
import '../../controller/admin_profile_controller.dart';

class QrUploadWidget extends GetView<AdminProfileController> {
  const QrUploadWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(child: _buildBody()),
          ],
        );
      }),
    );
  }

  // -------------------- BODY --------------------

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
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
          Text(AppStrings.qrScreenHeader.tr, style: f20BoldBlack),
          verticalSpace4,
          Text(
            AppStrings.qrScreenSubHeader.tr,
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
      child: Obx(() {
        // Access strengths to register listeners
        // ignore: unused_local_variable
        final _ = controller.existingQrUrls.length;
        // ignore: unused_local_variable, non_constant_identifier_names
        final __ = controller.selectedQrImages.length;

        return CustomImagePicker(
          pickerHeight: 50,
          title: AppStrings.qrImage.tr,
          existingImageUrls: controller.existingQrUrls,
          selectedImages: controller.selectedQrImages,
          onImagesChanged: controller.selectedQrImages.assignAll,
          isSingleSelection: true,
        );
      }),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _upiField(),
        verticalSpace20,
        _gstNumberField(),
        verticalSpace20,
        _buildChargesList(),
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
        _gstNumberField(),
        verticalSpace20,
        _buildChargesList(),
      ],
    );
  }

  // -------------------- DYNAMIC CHARGES LIST --------------------

  Widget _buildChargesList() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.charges.tr, style: f18BoldBlack),
              IconButton(
                onPressed: controller.addCharge,
                icon: const Icon(Icons.add_circle, color: AppColors.primary),
                tooltip: AppStrings.addCharge.tr,
              ),
            ],
          ),
          verticalSpace10,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.chargesList.length,
            separatorBuilder: (_, __) => verticalSpace15,
            itemBuilder: (context, index) {
              final charge = controller.chargesList[index];
              return _buildChargeItem(charge, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChargeItem(ChargeItem charge, int index) {
    final isMobile = !Helpers.isDesktop;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey300),
      ),
      child: isMobile
          ? _buildMobileChargeLayout(charge, index)
          : _buildDesktopChargeLayout(charge, index),
    );
  }

  Widget _buildMobileChargeLayout(ChargeItem charge, int index) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                titleText: AppStrings.chargeName.tr,
                hintText: AppStrings.chargeNameHintShort.tr,
                textEditingController: charge.nameCtrl,
                prefixIcon: Icons.label,
                isRequired: true,
              ),
            ),
            horizontalSpace10,
            Expanded(
              child: AppTextField(
                titleText: AppStrings.valueLabel.tr,
                hintText: '0',
                textEditingController: charge.valueCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.numbers,
                isRequired: true,
              ),
            ),
          ],
        ),
        verticalSpace10,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.type.tr, style: f12BoldGrey),
                  verticalSpace5,
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.grey300),
                      ),
                      child: DropdownButton<String>(
                        value: charge.type.value,
                        underline: const SizedBox(),
                        isDense: true,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(
                              value: 'percentage',
                              child: Text(AppStrings.percentSymbol.tr)),
                          DropdownMenuItem(
                              value: 'amount',
                              child: Text(AppStrings.rupeeSymbol.tr)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            charge.type.value = value;
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpace10,
            Column(
              children: [
                Text(AppStrings.active.tr, style: f12BoldGrey),
                verticalSpace5,
                Obx(
                  () => Checkbox(
                    value: charge.isActive.value,
                    onChanged: (value) {
                      if (value != null) {
                        charge.isActive.value = value;
                      }
                    },
                  ),
                ),
              ],
            ),
            if (controller.chargesList.length > 1)
              Column(
                children: [
                  const Text('',
                      style: f12BoldGrey), // Empty space for alignment
                  verticalSpace5,
                  IconButton(
                    onPressed: () => controller.removeCharge(index),
                    icon: const Icon(Icons.delete, color: AppColors.red),
                    tooltip: AppStrings.remove.tr,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopChargeLayout(ChargeItem charge, int index) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: AppTextField(
                titleText: AppStrings.chargeName.tr,
                hintText: AppStrings.chargeNameHint.tr,
                textEditingController: charge.nameCtrl,
                prefixIcon: Icons.label,
                isRequired: false,
              ),
            ),
            horizontalSpace10,
            Expanded(
              child: AppTextField(
                titleText: AppStrings.valueLabel.tr,
                hintText: '0',
                textEditingController: charge.valueCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.numbers,
                isRequired: false,
              ),
            ),
            horizontalSpace10,
            Column(
              children: [
                Text(AppStrings.type.tr, style: f12BoldGrey),
                verticalSpace5,
                Obx(
                  () => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.grey300),
                    ),
                    child: DropdownButton<String>(
                      value: charge.type.value,
                      underline: const SizedBox(),
                      isDense: true,
                      items: [
                        DropdownMenuItem(
                            value: 'percentage',
                            child: Text(AppStrings.percentSymbol.tr)),
                        DropdownMenuItem(
                            value: 'amount',
                            child: Text(AppStrings.rupeeSymbol.tr)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          charge.type.value = value;
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            horizontalSpace10,
            Column(
              children: [
                Text(AppStrings.active.tr, style: f12BoldGrey),
                verticalSpace5,
                Obx(
                  () => Checkbox(
                    value: charge.isActive.value,
                    onChanged: (value) {
                      if (value != null) {
                        charge.isActive.value = value;
                      }
                    },
                  ),
                ),
              ],
            ),
            if (controller.chargesList.length > 1)
              Column(
                children: [
                  const Text('',
                      style: f12BoldGrey), // Empty space for alignment
                  verticalSpace5,
                  IconButton(
                    onPressed: () => controller.removeCharge(index),
                    icon: const Icon(Icons.delete, color: AppColors.red),
                    tooltip: AppStrings.remove.tr,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  // -------------------- TEXT FIELDS --------------------

  Widget _upiField() {
    return AppTextField(
      titleText: AppStrings.upiId.tr,
      hintText: AppStrings.enterUpiId.tr,
      textEditingController: controller.upiIdCtrl,
      prefixIcon: Icons.account_balance,
      isRequired: false,
    );
  }

  Widget _gstNumberField() {
    return AppTextField(
      titleText: AppStrings.gstNumber.tr,
      hintText: AppStrings.gsthint.tr,
      textEditingController: controller.gstNumberCtrl,
      isRequired: false,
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

  // -------------------- SAVE BUTTON --------------------

  Widget _buildSaveButton() {
    return PrimaryButton(
      width: Helpers.isDesktop ? 400 : double.infinity,
      text: AppStrings.saveQrAndUpi.tr,
      onPressed: () async {
        await controller.createPaymentGST();
        Get.back();
      },
    );
  }

  bool validate() {
    return true;
  }
}
