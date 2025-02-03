import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/core/helpers/exports.dart';

class LoginWidget extends GetWidget<AuthController> {
  const LoginWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Get.height,
        color: AppColors.activeCardDot,
      ),
    );
  }
}
