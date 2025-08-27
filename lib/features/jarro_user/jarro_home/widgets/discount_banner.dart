import 'dart:async';
import 'package:vfoods/core/helpers/exports.dart';

class DiscountBannerSlider extends StatefulWidget {
  const DiscountBannerSlider({super.key});

  @override
  State<DiscountBannerSlider> createState() => _DiscountBannerSliderState();
}

class _DiscountBannerSliderState extends State<DiscountBannerSlider> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<Map<String, String>> _originalBanners = [
    {
      'image': Assets.icons.burger.path,
      'title': '30%',
      'subtitle': 'DISCOUNT ONLY\nVALID FOR TODAY!',
    },
    {
      'image': Assets.icons.burger.path,
      'title': '50%',
      'subtitle': 'BUY 1 GET 1\nPIZZA DEAL!',
    },
    {
      'image': Assets.icons.burger.path,
      'title': '15%',
      'subtitle': 'FRESH SALAD\nOFFER TODAY!',
    },
  ];

  late List<Map<String, String>> _banners;

  @override
  void initState() {
    super.initState();
    _banners = [..._originalBanners, _originalBanners[0]];
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_controller.hasClients) {
        _controller.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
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
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (index) {
              if (index == _banners.length - 1) {
                Future.delayed(const Duration(milliseconds: 200), () {
                  _controller.jumpToPage(0);
                });
              }
              setState(() {
                _currentPage = index % _originalBanners.length;
              });
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return _bannerCard(
                image: banner['image']!,
                title: banner['title']!,
                subtitle: banner['subtitle']!,
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _originalBanners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _currentPage == index ? 10 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentPage == index ? Colors.green : Colors.grey[300],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bannerCard({
    required String image,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left side text
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                // Right side image
                Image.asset(
                  image,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
