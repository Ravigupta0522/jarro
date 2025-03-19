import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../helpers/exports.dart';

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Dialog(
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        child: PopScope(
          canPop: true,
          child: UnconstrainedBox(
            child: Column(
              children: [
                UnconstrainedBox(
                  child: LoadingAnimationWidget.flickr(
                    leftDotColor: AppColors.orange,
                    rightDotColor: AppColors.primary,
                    size: 100,
                  ),
                ),
                Text(
                  text,
                  style: f16BoldBoldWhite,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ));
  }
}
