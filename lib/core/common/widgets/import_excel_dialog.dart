import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vfoods/core/helpers/app_helpers.dart';
import 'package:vfoods/core/helpers/exports.dart';

class ImportExcelDialog extends StatelessWidget {
  ImportExcelDialog(
      {super.key,
      required this.onFileSelected,
      this.title = AppStrings.importExcelTitle});
  final Function(PlatformFile?) onFileSelected;
  DropzoneViewController? controller;
  RxBool isDragging = false.obs;
  Rx<PlatformFile?> selectedFile = Rx<PlatformFile?>(null);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: Helpers.isDesktop ? 500 : double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            headerText(),
            const SizedBox(height: 10),
            filePickerBox(),
            const SizedBox(height: 10),
            actionButtons(),
          ],
        ),
      ),
    );
  }

  Text headerText() {
    return Text(title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
  }

  InkWell filePickerBox() {
    return InkWell(
      onTap: () async {
        selectedFile.value = await Helpers.pickSingleFile();
      },
      child: Container(
        height: 300,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDragging()
              ? AppColors.primary.withOpacity(0.2)
              : Colors.transparent,
          border: Border.all(color: AppColors.primary, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Obx(() => Stack(
              children: [
                dragWidget(),
                selectedFile.value == null
                    ? dragAndDropText()
                    : selectedFileDetail(),
              ],
            )),
      ),
    );
  }

  DropzoneView dragWidget() {
    return DropzoneView(
      operation: DragOperation.copy,
      cursor: CursorType.grab,
      onCreated: (ctrl) => controller = ctrl,
      onHover: () => isDragging.value = true,
      onLeave: () => isDragging.value = false,
      onDropFile: (file) async {
        String name = await controller!.getFilename(file);
        Uint8List data = await controller!.getFileData(file);

        if (name.endsWith(".xlsx") || name.endsWith(".xls")) {
          selectedFile.value = PlatformFile(
            name: name,
            size: data.length,
            bytes: data,
          );
          isDragging.value = false;
        } else {}
      },
    );
  }

  SizedBox dragAndDropText() {
    return const SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_upload,
            size: 40,
            color: AppColors.primary,
          ),
          SizedBox(height: 5),
          Text(AppStrings.dragAndDropText),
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

  Row actionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        OutlinedPrimaryButton(
          onPressed: Get.back,
          text: AppStrings.cancel,
        ),
        Obx(() => PrimaryButton(
            onPressed: selectedFile.value != null
                ? () {
                    Get.back();
                    onFileSelected(selectedFile.value);
                  }
                : null,
            text: AppStrings.import)),
      ],
    );
  }
}
