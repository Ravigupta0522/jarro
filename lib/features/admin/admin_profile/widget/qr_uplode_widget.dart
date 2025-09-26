import 'dart:io';
import '../../../../core/helpers/exports.dart';
import '../controller/admin_profile_controller.dart';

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
              padding: const EdgeInsets.all(20),
              child: Center(
                child: AnimatedShimmer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _qrImagePicker()),
                            horizontalSpace10,
                            Expanded(
                              child: AppTextField(
                                titleText: "UPI ID",
                                textEditingController: controller.upiIdCtrl,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        SizedBox(width: contentWidth, child: _qrImagePicker()),
                        verticalSpace20,
                        AppTextField(
                          titleText: "UPI ID",
                          textEditingController: controller.upiIdCtrl,
                        ),
                      ],
                      verticalSpace20,
                      SizedBox(
                        width: isDesktop ? contentWidth * 2 + 20 : contentWidth,
                        child: PrimaryButton(
                          text: "Save",
                          onPressed: controller.saveQr,
                        ),
                      ),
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

  Widget _qrImagePicker() {
    return Obx(() {
      final totalImages = [
        ...controller.existingQrUrls,
        ...controller.selectedQrImages
      ];
      final hasImages = totalImages.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("QR Image *", style: f14RegularBlack),
          verticalSpace8,
          InkWell(
            onTap: _pickQrImage,
            child: hasImages
                ? SizedBox(
                    height: 220,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: totalImages.length,
                      separatorBuilder: (_, __) => horizontalSpace8,
                      itemBuilder: (context, index) {
                        final fileOrUrl = totalImages[index];
                        return Stack(
                          children: [
                            SizedBox(
                              height: 220,
                              child: _buildImageWidget(fileOrUrl),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  if (fileOrUrl is String) {
                                    controller.existingQrUrls.removeAt(index);
                                  } else {
                                    controller.selectedQrImages.removeAt(index -
                                        controller.existingQrUrls.length);
                                  }
                                },
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  )
                : Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.grey400),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.grey200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            "Choose File",
                            style: f14RegularPrimary,
                          ),
                        ),
                        horizontalSpace10,
                        const Expanded(
                          child: Text(
                            "No file chosen",
                            style: f12RegularGrey,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      );
    });
  }

  Future<void> _pickQrImage() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png"],
      allowMultiple: false,
    );

    if (picked != null && picked.files.isNotEmpty) {
      final file = picked.files.first;

      // If web, use bytes; if mobile/desktop, use path
      PlatformFile platformFile;
      if (kIsWeb) {
        platformFile = PlatformFile(
          name: file.name,
          size: file.size,
          bytes: file.bytes,
        );
      } else {
        platformFile = PlatformFile(
          name: file.name,
          path: file.path,
          size: file.size,
        );
      }

      controller.selectedQrImages.clear();
      controller.selectedQrImages.add(platformFile);
    }
  }

  Widget _buildImageWidget(dynamic fileOrUrl) {
    if (fileOrUrl is String) {
      return Image.network(fileOrUrl, fit: BoxFit.contain);
    } else if (fileOrUrl is PlatformFile) {
      if (kIsWeb && fileOrUrl.bytes != null) {
        return Image.memory(fileOrUrl.bytes!, fit: BoxFit.contain);
      } else if (fileOrUrl.path != null) {
        return Image.file(File(fileOrUrl.path!), fit: BoxFit.contain);
      }
    }
    return const SizedBox();
  }
}
