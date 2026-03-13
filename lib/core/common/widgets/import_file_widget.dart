import 'package:vfoods/core/helpers/exports.dart';

// ignore: must_be_immutable
class ImportFileWidget extends StatelessWidget {
  ImportFileWidget(
      {super.key,
      required this.onConfirm,
      this.title,
      this.width,
      this.height,
      this.onConfirmText,
      this.allowedExtensions,
      this.isFileDetailVisible = true,
      this.onFileSelect,
      this.isActionButtonRequired = true});
  final Function(PlatformFile?) onConfirm;
  final Function(PlatformFile)? onFileSelect;

  RxBool isDragging = false.obs;
  final bool isFileDetailVisible;
  Rx<PlatformFile?> selectedFile = Rx<PlatformFile?>(null);
  final String? title;
  final double? width;
  final double? height;
  final String? onConfirmText;
  final bool isActionButtonRequired;
  final List<String>? allowedExtensions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: isActionButtonRequired ? const EdgeInsets.all(16) : null,
      width: width ?? (Helpers.isDesktop ? 500 : double.infinity),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          headerText(),
          verticalSpace10,
          filePickerBox(),
          if (isActionButtonRequired) ...[
            verticalSpace16,
            actionButtons(),
          ],
        ],
      ),
    );
  }

  Widget headerText() {
    return title != null
        ? Text(title!,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))
        : const SizedBox.shrink();
  }

  InkWell filePickerBox() {
    return InkWell(
      onTap: () async {
        selectedFile.value =
            await Helpers.pickSingleFile(allowedExtensions: allowedExtensions);
        if (selectedFile() != null) onFileSelect?.call(selectedFile.value!);
      },
      child: Obx(
        () => Container(
            height: height ?? 300,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDragging()
                  ? AppColors.red.withOpacity(0.2)
                  : Colors.transparent,
              border: Border.all(color: AppColors.primary, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                dragWidget(),
              ],
            )),
      ),
    );
  }

  Widget dragWidget() {
    return DropTarget(
      onDragDone: (detail) async {
        isDragging.value = false;
        String name = detail.files.first.name;
        Uint8List data = await detail.files.first.readAsBytes();

        if (allowedExtensions != null &&
            allowedExtensions!
                .any((ext) => name.toLowerCase().endsWith('.$ext'))) {
          selectedFile.value = PlatformFile(
            name: name,
            size: data.length,
            bytes: data,
            path: detail.files.first.path,
          );
          isDragging.value = false;
          if (selectedFile() != null) onFileSelect?.call(selectedFile.value!);
        } else {
          // Handle the unsupported extension case
        }
      },
      onDragEntered: (detail) {
        isDragging.value = true;
      },
      onDragExited: (detail) {
        isDragging.value = false;
      },
      child: selectedFile.value == null && isFileDetailVisible == false
          ? dragAndDropText()
          : selectedFileDetail(),
    );
  }

  SizedBox dragAndDropText() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.cloud_upload,
            size: 40,
            color: AppColors.primary,
          ),
          const SizedBox(height: 5),
          Text(
            AppStrings.dragAndDropText.tr,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  SizedBox selectedFileDetail() {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.file_present, size: 40, color: Colors.blue),
          Flexible(
            child: Text(selectedFile.value!.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget actionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: OutlinedPrimaryButton(
            onPressed: Get.back,
            text: AppStrings.cancel.tr,
          ),
        ),
        horizontalSpace10,
        Obx(
          () => Expanded(
            child: PrimaryButton(
                onPressed: selectedFile.value != null
                    ? () {
                        Get.back();
                        onConfirm(selectedFile.value);
                      }
                    : null,
                text: onConfirmText ?? AppStrings.import.tr),
          ),
        ),
      ],
    );
  }
}
