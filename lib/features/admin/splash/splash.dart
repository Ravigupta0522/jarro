import '../../../core/helpers/exports.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux
    ].contains(Theme.of(context).platform);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: isDesktop
            ? null
            : const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.brandPurple,
                  ],
                ),
              ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  logoImg(),
                ],
              ),
            ),
            versionAndCompany(isDesktop),
          ],
        ),
      ),
    );
  }

  TweenAnimationBuilder<double> logoImg() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Image.asset(
        Assets.icons.logo.path,
        width: 400,
        fit: BoxFit.contain,
      ),
    );
  }

  Positioned versionAndCompany(bool isDesktop) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Version 1.0.0',
            style: TextStyle(
              fontSize: 12,
              color: isDesktop
                  ? AppColors.black.withOpacity(0.6)
                  : Colors.white.withOpacity(0.6),
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          verticalSpace3,
          Text(
            'Powered by vSafe Software Private Limited',
            style: TextStyle(
              fontSize: 13,
              color: isDesktop
                  ? Colors.black.withOpacity(0.7)
                  : Colors.white.withOpacity(0.7),
              fontWeight: FontWeight.w400,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
