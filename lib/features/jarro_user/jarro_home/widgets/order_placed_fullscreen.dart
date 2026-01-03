import '../../../../core/helpers/exports.dart';

class OrderPlacedFullScreen extends StatelessWidget {
  const OrderPlacedFullScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAnimation(),
                verticalSpace24,
                _buildTitle(),
                verticalSpace8,
                _buildSubtitle(),
                verticalSpace30,
                _buildContinueButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ---------------- UI METHODS ----------------

  Widget _buildAnimation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withOpacity(0.08),
      ),
      child: Lottie.asset(
        Assets.lottie.orderPlaced.path,
        width: 200,
        height: 200,
        repeat: false,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'Order Placed Successfully 🎉',
      textAlign: TextAlign.center,
      style: f24BoldBlack.copyWith(
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'Thank you for your order!\nWe’re preparing it fresh and it’ll reach you soon 🍽️',
      textAlign: TextAlign.center,
      style: f14RegularGrey.copyWith(
        height: 1.5,
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: PrimaryButton(
        text: 'Back to Home',
        onPressed: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }
}
