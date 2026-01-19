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
  final bool isSingleSelection;

  const CustomImagePicker({
    super.key,
    required this.existingImageUrls,
    required this.selectedImages,
    this.onImagesChanged,
    this.title = AppStrings.uploadImages,
    this.pickerHeight = 45,
    this.pickerWidth = double.infinity,
    this.isSingleSelection = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.image,
                color: AppColors.primary,
                size: 16,
              ),
            ),
            horizontalSpace8,
            Text(title, style: f14SemiboldBlack),
          ],
        ),
        verticalSpace12,
        Builder(builder: (context) {
          final totalImages = (isSingleSelection && selectedImages.isNotEmpty)
              ? [...selectedImages]
              : [...existingImageUrls, ...selectedImages];
          final hasImages = totalImages.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: _pickImages,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: pickerHeight,
                  width: pickerWidth,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(
                      color: hasImages
                          ? AppColors.primary.withOpacity(0.3)
                          : AppColors.grey400,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primary.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_upload_outlined,
                              color: AppColors.white,
                              size: 16,
                            ),
                            horizontalSpace6,
                            const Text(
                              AppStrings.chooseFile,
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      horizontalSpace12,
                      Expanded(
                        child: Text(
                          hasImages
                              ? "${totalImages.length} ${AppStrings.fileSelected}"
                              : AppStrings.noFileChosen,
                          style: f12RegularGrey.copyWith(
                            color: hasImages
                                ? AppColors.primary
                                : AppColors.grey600,
                            fontWeight:
                                hasImages ? FontWeight.w600 : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasImages)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${totalImages.length}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (hasImages) ...[
                verticalSpace12,
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.grey300,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.photo_library,
                            color: AppColors.primary,
                            size: 16,
                          ),
                          horizontalSpace6,
                          Text(
                            'Selected Images',
                            style: f12SemiboldBlack.copyWith(
                              color: AppColors.grey800,
                            ),
                          ),
                        ],
                      ),
                      verticalSpace10,
                      SizedBox(
                        height: 110,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: totalImages.length,
                          separatorBuilder: (_, __) => horizontalSpace10,
                          itemBuilder: (context, index) {
                            Widget imageWidget;

                            bool isExisting = false;

                            if (isSingleSelection &&
                                selectedImages.isNotEmpty) {
                              final file = totalImages[index] as PlatformFile;
                              if (kIsWeb && file.bytes != null) {
                                imageWidget = Image.memory(
                                  file.bytes!,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                );
                              } else if (file.path!.startsWith('http')) {
                                imageWidget = Image.network(
                                  file.path!,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                );
                              } else {
                                imageWidget = Image.file(
                                  File(file.path!),
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                );
                              }
                            } else {
                              if (index < existingImageUrls.length) {
                                isExisting = true;
                                final url = existingImageUrls[index];
                                final imageUrl = url.startsWith('http')
                                    ? url
                                    : '${AppConstants.baseUrl}/$url';
                                imageWidget = Image.network(
                                  imageUrl,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 110,
                                    height: 110,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.broken_image),
                                  ),
                                );
                              } else {
                                final file = selectedImages[
                                    index - existingImageUrls.length];
                                if (kIsWeb && file.bytes != null) {
                                  imageWidget = Image.memory(
                                    file.bytes!,
                                    width: 110,
                                    height: 110,
                                    fit: BoxFit.cover,
                                  );
                                } else if (file.path!.startsWith('http')) {
                                  imageWidget = Image.network(
                                    file.path!,
                                    width: 110,
                                    height: 110,
                                    fit: BoxFit.cover,
                                  );
                                } else {
                                  imageWidget = Image.file(
                                    File(file.path!),
                                    width: 110,
                                    height: 110,
                                    fit: BoxFit.cover,
                                  );
                                }
                              }
                            }

                            return Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: AppColors.white,
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: imageWidget,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () {
                                      if (isSingleSelection) {
                                        // In single selection mode, check if it's existing or new
                                        if (selectedImages.isNotEmpty) {
                                          // It's a newly selected image
                                          onImagesChanged?.call([]);
                                        } else if (existingImageUrls
                                            .isNotEmpty) {
                                          // It's an existing image
                                          existingImageUrls.clear();
                                          onImagesChanged?.call([]);
                                        }
                                      } else if (isExisting) {
                                        existingImageUrls.removeAt(index);
                                        // Notify with current selectedImages
                                        onImagesChanged
                                            ?.call([...selectedImages]);
                                      } else {
                                        // Remove from selectedImages
                                        final updatedImages = [
                                          ...selectedImages
                                        ];
                                        updatedImages.removeAt(
                                            index - existingImageUrls.length);
                                        // Notify with updated list
                                        onImagesChanged?.call(updatedImages);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.red,
                                            AppColors.red.withOpacity(0.8),
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 4,
                                  left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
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
                  ),
                ),
              ],
            ],
          );
        }),
        verticalSpace8,
        Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: AppColors.grey600,
              size: 14,
            ),
            horizontalSpace6,
            Expanded(
              child: Text(
                AppStrings.uploadGuidelines,
                style: f12RegularGrey.copyWith(
                  color: AppColors.grey600,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _pickImages() async {
    if (kDebugMode) {
      print("CustomImagePicker: _pickImages called");
    }

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png"],
      allowMultiple: !isSingleSelection,
    );

    if (kDebugMode) {
      print("CustomImagePicker: Picked files: ${picked?.files.length ?? 0}");
    }

    if (picked != null && picked.files.isNotEmpty) {
      // Validate file size (200 KB = 204,800 bytes)
      const int maxSizeInBytes = 204800; // 200 KB
      List<PlatformFile> validFiles = [];

      for (var file in picked.files) {
        final fileSize = file.size;
        if (fileSize > maxSizeInBytes) {
          final fileSizeInKB = (fileSize / 1024).toStringAsFixed(2);
          Helpers.showSnackBar(
              'Image "${file.name}" is too large (${fileSizeInKB} KB). Maximum allowed size is 200 KB.');
        } else {
          validFiles.add(file);
        }
      }

      if (validFiles.isEmpty) {
        return; // No valid files to add
      }

      if (kDebugMode) {
        print(
            "CustomImagePicker: Adding ${validFiles.length} valid files to selectedImages");
      }

      // Create a new list with existing + new images
      final updatedImages =
          isSingleSelection ? validFiles : [...selectedImages, ...validFiles];

      if (kDebugMode) {
        print("CustomImagePicker: Total images now: ${updatedImages.length}");
      }

      // Call the callback with the new list
      onImagesChanged?.call(updatedImages);
    }
  }
}
