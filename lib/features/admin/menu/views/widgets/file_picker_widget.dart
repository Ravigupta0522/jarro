import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../../../core/helpers/exports.dart';
import '../../menu_controller.dart';

class FilePickerWidget extends GetView<AppMenuController> {
  const FilePickerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Upload Images", style: f16SemiBoldGrey),
        verticalSpace10,
        PrimaryButton(
          text: "Pick Images",
          onPressed: () async {
            FilePickerResult? result = await FilePicker.platform.pickFiles(
              allowMultiple: true,
              type: FileType.custom,
              allowedExtensions: ['jpg', 'jpeg', 'png'],
            );

            if (result != null) {
              controller.selectedImages.assignAll(result.files);
            }
          },
        ),
        verticalSpace10,
        Obx(() {
          if (controller.selectedImages.isEmpty) {
            return const Text(
              "No images selected.",
            );
          }
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: controller.selectedImages.map((file) {
              return SizedBox(
                width: 100,
                height: 100,
                child: kIsWeb
                    ? Image.memory(file.bytes!, fit: BoxFit.cover)
                    : Image.file(File(file.path!), fit: BoxFit.cover),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}
