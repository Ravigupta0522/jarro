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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAnimation(),
                verticalSpace30,
                _buildTitle(),
                verticalSpace10,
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
    return Lottie.asset(
      Assets.lottie.orderPlaced.path,
      width: 240,
      height: 240,
      repeat: false,
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Order Placed 🎉',
      style: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        letterSpacing: 0.5,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'Woohoo! Your delicious order is on its way 🍴\nSit back & relax while we prepare it.',
      textAlign: TextAlign.center,
      style: f16RegularBlack.copyWith(color: AppColors.black54, height: 1.4),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryButton(
        text: 'Continue',
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
