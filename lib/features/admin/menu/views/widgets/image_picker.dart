import 'dart:io';
import '../../../../../core/helpers/exports.dart';

typedef OnImagesChanged = void Function(List<PlatformFile> newImages);

class CustomImagePicker extends StatefulWidget {
  final RxList<String> existingImageUrls;
  final RxList<PlatformFile> selectedImages;
  final OnImagesChanged? onImagesChanged;
  final String title;
  final double pickerHeight;
  final double pickerWidth;
  final bool isSingleSelection;

  CustomImagePicker({
    super.key,
    required this.existingImageUrls,
    required this.selectedImages,
    this.onImagesChanged,
    String? title,
    this.pickerHeight = 45,
    this.pickerWidth = double.infinity,
    this.isSingleSelection = false,
  }) : title = title ?? AppStrings.uploadImages;

  @override
  State<CustomImagePicker> createState() => _CustomImagePickerState();
}

class _CustomImagePickerState extends State<CustomImagePicker> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Register listeners by accessing the RxList properties
      final totalImages =
          (widget.isSingleSelection && widget.selectedImages.isNotEmpty)
              ? [...widget.selectedImages]
              : [...widget.existingImageUrls, ...widget.selectedImages];
      final hasImages = totalImages.isNotEmpty;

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
              Text(widget.title, style: f14SemiboldBlack),
            ],
          ),
          verticalSpace12,
          MouseRegion(
            onEnter: (_) => setState(() => _isHovering = true),
            onExit: (_) => setState(() => _isHovering = false),
            child: InkWell(
              onTap: _pickImages,
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: widget.pickerHeight,
                width: widget.pickerWidth,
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
                      color: _isHovering
                          ? AppColors.primary.withOpacity(0.15)
                          : AppColors.primary.withOpacity(0.05),
                      blurRadius: _isHovering ? 12 : 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    AnimatedScale(
                      scale: _isHovering ? 1.05 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _isHovering
                                ? [
                                    AppColors.primary.withOpacity(0.9),
                                    AppColors.primary.withOpacity(0.7),
                                  ]
                                : [
                                    AppColors.primary,
                                    AppColors.primary.withOpacity(0.8),
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary
                                  .withOpacity(_isHovering ? 0.4 : 0.3),
                              blurRadius: _isHovering ? 6 : 4,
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
                            Text(
                              AppStrings.chooseFile,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    horizontalSpace12,
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: f12RegularGrey.copyWith(
                          color:
                              hasImages ? AppColors.primary : AppColors.grey600,
                          fontWeight:
                              hasImages ? FontWeight.w600 : FontWeight.normal,
                        ),
                        child: Text(
                          hasImages
                              ? "${totalImages.length} ${AppStrings.fileSelected}"
                              : AppStrings.noFileChosen,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (hasImages)
                      AnimatedScale(
                        scale: _isHovering ? 1.1 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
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
                      ),
                  ],
                ),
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
                mainAxisSize: MainAxisSize.min,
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
                        // Determine if this image is from existing URLs or newly selected
                        final isExisting =
                            index < widget.existingImageUrls.length;

                        return _ImagePreviewCard(
                          index: index,
                          totalImages: totalImages,
                          existingImageUrls: widget.existingImageUrls,
                          selectedImages: widget.selectedImages,
                          isSingleSelection: widget.isSingleSelection,
                          onRemove: () {
                            if (widget.isSingleSelection) {
                              // In single selection mode, clear everything
                              widget.existingImageUrls.clear();
                              widget.selectedImages.clear();
                              widget.onImagesChanged?.call([]);
                            } else if (isExisting) {
                              // Remove from existing URLs
                              widget.existingImageUrls.removeAt(index);
                              widget.existingImageUrls.refresh();
                            } else {
                              // Remove from selected images
                              final selectedIndex =
                                  index - widget.existingImageUrls.length;
                              if (selectedIndex >= 0 &&
                                  selectedIndex <
                                      widget.selectedImages.length) {
                                widget.selectedImages.removeAt(selectedIndex);
                                widget.selectedImages.refresh();
                              }
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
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
    });
  }

  void _pickImages() async {
    if (kDebugMode) {
      print("CustomImagePicker: _pickImages called");
    }

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png"],
      allowMultiple: !widget.isSingleSelection,
    );

    if (kDebugMode) {
      print("CustomImagePicker: Picked files: ${picked?.files.length ?? 0}");
    }

    if (picked != null && picked.files.isNotEmpty) {
      if (kDebugMode) {
        print(
            "CustomImagePicker: Adding ${picked.files.length} files to selectedImages");
      }

      final updatedImages = widget.isSingleSelection
          ? picked.files
          : [...widget.selectedImages, ...picked.files];

      if (kDebugMode) {
        print("CustomImagePicker: Total images now: ${updatedImages.length}");
      }

      widget.onImagesChanged?.call(updatedImages);
    }
  }
}

class _ImagePreviewCard extends StatefulWidget {
  final int index;
  final List<dynamic> totalImages;
  final RxList<String> existingImageUrls;
  final RxList<PlatformFile> selectedImages;
  final bool isSingleSelection;
  final VoidCallback onRemove;

  const _ImagePreviewCard({
    required this.index,
    required this.totalImages,
    required this.existingImageUrls,
    required this.selectedImages,
    required this.isSingleSelection,
    required this.onRemove,
  });

  @override
  State<_ImagePreviewCard> createState() => _ImagePreviewCardState();
}

class _ImagePreviewCardState extends State<_ImagePreviewCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (widget.isSingleSelection && widget.selectedImages.isNotEmpty) {
      // Safety check: ensure index is valid
      if (widget.index >= widget.totalImages.length) {
        imageWidget = Container(
          width: 110,
          height: 110,
          color: Colors.grey[300],
          child: const Icon(Icons.broken_image),
        );
      } else {
        final file = widget.totalImages[widget.index] as PlatformFile;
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
    } else {
      if (widget.index < widget.existingImageUrls.length) {
        final url = widget.existingImageUrls[widget.index];
        final imageUrl =
            url.startsWith('http') ? url : '${AppConstants.baseUrl}/$url';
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
        // Safety check: ensure we have a valid index in selectedImages
        final selectedIndex = widget.index - widget.existingImageUrls.length;
        if (selectedIndex < 0 ||
            selectedIndex >= widget.selectedImages.length) {
          imageWidget = Container(
            width: 110,
            height: 110,
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image),
          );
        } else {
          final file = widget.selectedImages[selectedIndex];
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
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(_isHovering ? 0.2 : 0.1),
                    blurRadius: _isHovering ? 10 : 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _isHovering
                          ? AppColors.primary.withOpacity(0.5)
                          : AppColors.white,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: imageWidget,
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              top: _isHovering ? 4 : 4,
              right: _isHovering ? 4 : 4,
              child: AnimatedOpacity(
                opacity: _isHovering ? 1.0 : 0.7,
                duration: const Duration(milliseconds: 200),
                child: AnimatedScale(
                  scale: _isHovering ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: GestureDetector(
                    onTap: widget.onRemove,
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
                            color: Colors.black.withOpacity(0.3),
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
              ),
            ),
            Positioned(
              bottom: 4,
              left: 4,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: _isHovering
                      ? AppColors.primary.withOpacity(0.9)
                      : Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${widget.index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
