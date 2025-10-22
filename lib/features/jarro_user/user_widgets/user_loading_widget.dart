import 'package:vfoods/core/helpers/exports.dart';

class UserLoadingWidget extends StatelessWidget {
  final String? message;
  final double size;
  final String? lottieAsset;

  const UserLoadingWidget({
    super.key,
    this.message,
    this.size = 200,
    this.lottieAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Lottie.asset(
          lottieAsset ?? Assets.lottie.loading.path,
          width: size,
          height: size,
          repeat: true,
        ),
        if (message != null) ...[
          Text(
            message!,
            style: f16BoldGrey,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
