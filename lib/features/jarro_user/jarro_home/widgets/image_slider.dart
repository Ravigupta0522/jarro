import 'dart:async';
import '../../../../core/helpers/exports.dart';

class HomeBannerSlider extends StatefulWidget {
  final List<String> banners;

  const HomeBannerSlider({super.key, required this.banners});

  @override
  State<HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<HomeBannerSlider> {
  final PageController _controller = PageController(initialPage: 1000);
  int _currentPage = 1000;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentPage = 1000;
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (widget.banners.isEmpty) return;

      _currentPage++;
      _controller.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 600),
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
    final size = MediaQuery.of(context).size;
    final banners = widget.banners;
    // Responsive height: mobile = 0.12, tablet/desktop = 0.25
    double sliderHeight;
    if (size.width >= 900) {
      sliderHeight = size.height * 0.25;
    } else if (size.width >= 600) {
      sliderHeight = size.height * 0.20;
    } else {
      sliderHeight = size.height * 0.15;
    }

    if (banners.isEmpty) {
      return SizedBox(
        height: sliderHeight,
        child: const Center(child: Text("No banners available")),
      );
    }

    return Stack(
      children: [
        SizedBox(
          height: sliderHeight,
          width: double.infinity,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final bannerIndex = index % banners.length;
              final banner = banners[bannerIndex];

              if (banner.startsWith('http')) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      10,
                    ),
                    child: Image.network(
                      banner,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      banner,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                );
              }
            },
          ),
        ),
        // Dots indicator
        Positioned(
          bottom: 5,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: (_currentPage % banners.length) == index ? 14 : 8,
                height: (_currentPage % banners.length) == index ? 14 : 8,
                decoration: BoxDecoration(
                  color: (_currentPage % banners.length) == index
                      ? AppColors.blue
                      : Colors.white54,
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
