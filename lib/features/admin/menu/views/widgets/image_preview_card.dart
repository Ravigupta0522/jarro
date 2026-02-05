import 'dart:io';
import '../../../../../core/helpers/exports.dart';

class ImagePreviewCard extends StatefulWidget {
  final int index;
  final List<dynamic> totalImages;
  final RxList<String> existingImageUrls;
  final RxList<PlatformFile> selectedImages;
  final bool isSingleSelection;
  final VoidCallback onRemove;

  const ImagePreviewCard({
    super.key,
    required this.index,
    required this.totalImages,
    required this.existingImageUrls,
    required this.selectedImages,
    required this.isSingleSelection,
    required this.onRemove,
  });

  @override
  State<ImagePreviewCard> createState() => _ImagePreviewCardState();
}

class _ImagePreviewCardState extends State<ImagePreviewCard> {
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
                  style: f10boldWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
