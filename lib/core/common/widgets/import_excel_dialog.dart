import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vfoods/core/helpers/app_helpers.dart';

class ImportExcelDialog extends StatefulWidget {
  @override
  _ImportExcelDialogState createState() => _ImportExcelDialogState();
}

class _ImportExcelDialogState extends State<ImportExcelDialog> {
  DropzoneViewController? controller;
  bool isDragging = false;
  PlatformFile? selectedFile;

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
            // Title
            const Text("Import Excel File",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // Drag & Drop Area
            Container(
              height: 300,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDragging
                    ? Colors.blue.withOpacity(0.2)
                    : Colors.transparent,
                border: Border.all(color: Colors.blue, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  DropzoneView(
                    operation: DragOperation.copy,
                    cursor: CursorType.grab,
                    onCreated: (ctrl) => controller = ctrl,
                    onHover: () => setState(() => isDragging = true),
                    onLeave: () => setState(() => isDragging = false),
                    onDropFile: (file) async {
                      String name = await controller!.getFilename(file);
                      Uint8List data = await controller!.getFileData(file);

                      if (name.endsWith(".xlsx") || name.endsWith(".xls")) {
                        setState(() {
                          selectedFile = PlatformFile(
                            name: name,
                            size: data.length,
                            bytes: data,
                          );
                          isDragging = false;
                        });
                      } else {
                        Get.snackbar(
                            "Invalid File", "Only Excel files are allowed.",
                            backgroundColor: Colors.red,
                            colorText: Colors.white);
                      }
                    },
                  ),
                  selectedFile == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_upload,
                                size: 40, color: Colors.blue),
                            SizedBox(height: 5),
                            Text("Drag & Drop Excel File Here"),
                          ],
                        )
                      : Center(
                          child: Row(
                            children: [
                              const Icon(Icons.file_present,
                                  size: 40, color: Colors.blue),
                              Expanded(
                                child: Text(selectedFile!.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child:
                      const Text("Cancel", style: TextStyle(color: Colors.red)),
                ),
                ElevatedButton(
                  onPressed: selectedFile != null
                      ? () {
                          Get.snackbar("Success", "File Imported Successfully!",
                              backgroundColor: Colors.green,
                              colorText: Colors.white);
                          Get.back();
                        }
                      : null,
                  child: const Text("Import"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Show Dialog Function

