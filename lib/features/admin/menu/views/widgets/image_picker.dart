import 'package:vfoods/features/admin/menu/views/widgets/image_preview_card.dart';
import '../../../../../core/helpers/exports.dart';

typedef OnImagesChanged = void Function(List<PlatformFile> newImages);

class CustomImagePicker extends StatefulWidget {
  final RxList<String> existingImageUrls;
  final RxList<PlatformFile> selectedImages;
  final OnImagesChanged? onImagesChanged;
  final String? title;
  final double pickerHeight;
  final double pickerWidth;
  final bool isSingleSelection;

  const CustomImagePicker({
    super.key,
    required this.existingImageUrls,
    required this.selectedImages,
    this.onImagesChanged,
    this.title,
    this.pickerHeight = 45,
    this.pickerWidth = double.infinity,
    this.isSingleSelection = false,
  });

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
              Text(widget.title ?? AppStrings.uploadImages.tr,
                  style: f14SemiboldBlack),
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
                              AppStrings.chooseFile.tr,
                              style: f13SemiboldWhite,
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
                              ? "${totalImages.length} ${AppStrings.fileSelected.tr}"
                              : AppStrings.noFileChosen.tr,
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
                            style: f12BoldPrimary,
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
                        AppStrings.selectedImages.tr,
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

                        return ImagePreviewCard(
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
                  AppStrings.uploadGuidelines.tr,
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
