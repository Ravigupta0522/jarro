import 'package:vfoods/core/helpers/exports.dart';

class LanguageSelectionDialog extends StatelessWidget {
  const LanguageSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    // We use a local observable for the dialog's state to ensure immediate UI feedback
    // though the dialog closes on selection.
    final currentCode = Get.locale?.languageCode ?? 'en';
    final RxString selectedCode = currentCode.obs;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: Helpers.isDesktop ? 450 : double.infinity,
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
            _buildHeader(context),
            verticalSpace25,
            const Divider(height: 1),
            verticalSpace25,
            _buildLanguageOptions(context, selectedCode),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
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
            Icons.translate_rounded,
            color: AppColors.white,
            size: 28,
          ),
        ),
        horizontalSpace16,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.changeAppLanguage.tr,
                style: f20BoldBlack,
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.selectLanguage.tr,
                style: f14RegularGrey,
              ),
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
    );
  }

  Widget _buildLanguageOptions(BuildContext context, RxString selectedCode) {
    return Obx(() {
      final currentLanguage = selectedCode.value;

      return Column(
        children: [
          _languageOption(
            label: "English",
            code: "en",
            isSelected: currentLanguage == "en",
            onTap: () => _updateLanguage("en", selectedCode),
          ),
          verticalSpace16,
          _languageOption(
            label: "हिंदी", // Hindi in Hindi script
            code: "hi",
            isSelected: currentLanguage == "hi",
            onTap: () => _updateLanguage("hi", selectedCode),
          ),
        ],
      );
    });
  }

  void _updateLanguage(String code, RxString selectedCode) {
    // Update local state
    selectedCode.value = code;

    // Update app state
    StorageService().setLanguageCode(code);
    Get.updateLocale(Locale(code, code == 'hi' ? 'IN' : 'US'));

    // Close dialog
    Get.back();
  }

  Widget _languageOption({
    required String label,
    required String code,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.04)
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.grey200,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                          ],
                        )
                      : null,
                  color: isSelected ? null : AppColors.grey200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    code.toUpperCase(),
                    style: f16BoldWhite.copyWith(
                      color: isSelected ? AppColors.white : AppColors.grey600,
                    ),
                  ),
                ),
              ),
              horizontalSpace20,
              Expanded(
                child: Text(
                  label,
                  style: isSelected
                      ? f18BoldBlack.copyWith(color: AppColors.primary)
                      : f18RegularBlack,
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: AppColors.white,
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
