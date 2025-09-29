import 'dart:io';
import '../../../../../core/helpers/exports.dart';

typedef OnImagesChanged = void Function(List<PlatformFile> newImages);

class CustomImagePicker extends StatelessWidget {
  final List<String> existingImageUrls;
  final List<PlatformFile> selectedImages;
  final OnImagesChanged? onImagesChanged;
  final String title;
  final double pickerHeight;
  final double pickerWidth;

  const CustomImagePicker({
    super.key,
    this.existingImageUrls = const [],
    this.selectedImages = const [],
    this.onImagesChanged,
    this.title = AppStrings.uploadImages,
    this.pickerHeight = 45,
    this.pickerWidth = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: f14SemiboldGrey),
        verticalSpace8,
        Obx(() {
          final totalImages = [...existingImageUrls, ...selectedImages];
          final hasImages = totalImages.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: _pickImages,
                child: Container(
                  height: pickerHeight,
                  width: pickerWidth,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey400),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: double.infinity, // fills picker height
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.grey200,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.grey300),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          AppStrings.chooseFile,
                          style: f14BoldPrimary,
                        ),
                      ),
                      horizontalSpace10,
                      Expanded(
                        child: Text(
                          hasImages
                              ? "${totalImages.length} ${AppStrings.fileSelected}"
                              : AppStrings.noFileChosen,
                          style: f12RegularGrey,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpace8,
              if (hasImages)
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: totalImages.length,
                    separatorBuilder: (_, __) => horizontalSpace8,
                    itemBuilder: (context, index) {
                      Widget imageWidget;

                      if (index < existingImageUrls.length) {
                        final url = existingImageUrls[index];
                        imageWidget = Image.network(
                          url,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              width: 100,
                              height: 100,
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image)),
                        );
                      } else {
                        final file =
                            selectedImages[index - existingImageUrls.length];
                        if (kIsWeb && file.bytes != null) {
                          imageWidget = Image.memory(
                            file.bytes!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          );
                        } else if (file.path!.startsWith('http')) {
                          imageWidget = Image.network(
                            file.path!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          );
                        } else {
                          imageWidget = Image.file(
                            File(file.path!),
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          );
                        }
                      }

                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageWidget,
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () {
                                if (index < existingImageUrls.length) {
                                  existingImageUrls.removeAt(index);
                                } else {
                                  selectedImages.removeAt(
                                      index - existingImageUrls.length);
                                }
                                onImagesChanged?.call(selectedImages);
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
                ),
            ],
          );
        }),
        const Text(AppStrings.uploadGuidelines, style: f12SemiboldGrey),
      ],
    );
  }

  void _pickImages() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png"],
      allowMultiple: true,
    );

    if (picked != null && picked.files.isNotEmpty) {
      selectedImages.addAll(picked.files);
      onImagesChanged?.call(selectedImages);
    }
  }
}
