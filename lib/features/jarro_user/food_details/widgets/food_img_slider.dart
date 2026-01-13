import 'dart:async';
import '../../../../core/helpers/exports.dart';

class FoodImageSlider extends StatefulWidget {
  final List<String>? imageUrls;

  const FoodImageSlider({super.key, this.imageUrls});

  @override
  State<FoodImageSlider> createState() => _FoodImageSliderState();
}

class _FoodImageSliderState extends State<FoodImageSlider> {
  final PageController _controller =
      PageController(initialPage: 1000); // large number for loop effect
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentPage = 1000; // sync with controller initialPage
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (widget.imageUrls == null || widget.imageUrls!.isEmpty) return;

      _currentPage++;
      _controller.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    final images = widget.imageUrls == null || widget.imageUrls!.isEmpty
        ? [Assets.icons.burger.path]
        : widget.imageUrls!;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SizedBox(
            height: size.height * 0.25,
            width: double.infinity,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                final imageIndex = index % images.length;
                if (images[imageIndex].startsWith('http')) {
                  return Image.network(
                    images[imageIndex],
                    fit: BoxFit.cover,
                    width: double.infinity,
                  );
                } else {
                  return Image.asset(
                    images[imageIndex],
                    fit: BoxFit.cover,
                    width: double.infinity,
                  );
                }
              },
            ),
          ),
        ),
        // Close button
        Positioned(
          top: 14,
          right: 14,
          child: CircleAvatar(
            backgroundColor: Colors.black54,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Get.back(),
            ),
          ),
        ),
        // Dots indicator
        Positioned(
          bottom: 8,
          left: 0,
          right: 15,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(
              images.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: (_currentPage % images.length) == index ? 15 : 8,
                height: (_currentPage % images.length) == index ? 13 : 8,
                decoration: BoxDecoration(
                  color: (_currentPage % images.length) == index
                      ? AppColors.blue
                      : AppColors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
