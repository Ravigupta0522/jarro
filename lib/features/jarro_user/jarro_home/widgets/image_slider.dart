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

    // Responsive height calculation to prevent overflow
    double sliderHeight;
    if (Helpers.isMobile) {
      sliderHeight = 160; // Fixed height for mobile
    } else if (Helpers.isDesktop) {
      sliderHeight = size.height * 0.28; // 28% for desktop
    } else {
      sliderHeight = size.height * 0.22; // 22% for tablet
    }

    // Ensure minimum and maximum constraints
    sliderHeight = sliderHeight.clamp(140.0, 400.0);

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

              final horizontalPadding = Helpers.isMobile ? 8.0 : 10.0;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background Image
                      banner.startsWith('http')
                          ? Image.network(
                              banner,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.grey200,
                                  child: const Center(
                                    child: Icon(Icons.image_not_supported,
                                        size: 50, color: AppColors.grey),
                                  ),
                                );
                              },
                            )
                          : Image.asset(
                              banner,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.grey200,
                                  child: const Center(
                                    child: Icon(Icons.image_not_supported,
                                        size: 50, color: AppColors.grey),
                                  ),
                                );
                              },
                            ),
                      // Gradient Overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Promotional Text
                      _buildPromoText(bannerIndex),
                    ],
                  ),
                ),
              );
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

  Widget _buildPromoText(int bannerIndex) {
    final promoData = _getPromoData(bannerIndex);
    final isMobile = Helpers.isMobile;

    return Positioned(
      left: 20,
      top: 0,
      bottom: 0,
      child: Container(
        width: isMobile ? 180 : 300,
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appName.tr.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 24 : 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              promoData['title']!,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 14 : 20,
                fontWeight: FontWeight.w600,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              promoData['subtitle']!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: isMobile ? 11 : 14,
                fontWeight: FontWeight.w400,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, String> _getPromoData(int index) {
    final banners = [
      {
        'title': AppStrings.jarroTableOrdering.tr,
        'subtitle': AppStrings.scanBrowseOrder.tr,
      },
      {
        'title': AppStrings.dineSmarter.tr,
        'subtitle': AppStrings.skipWaitingOrder.tr,
      },
      {
        'title': AppStrings.payFromTable.tr,
        'subtitle': AppStrings.securePayments.tr,
      },
      {
        'title': AppStrings.kitchenGetsOrder.tr,
        'subtitle': AppStrings.fasterService.tr,
      },
    ];

    return banners[index % banners.length];
  }
}
