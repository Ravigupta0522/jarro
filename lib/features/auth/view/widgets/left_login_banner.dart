import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/gen/assets.gen.dart';

import '../../../../core/helpers/exports.dart';

class LeftLoginBanner extends StatelessWidget {
  const LeftLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Get.height,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.primary,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(Assets.icons.logo.path),
          ],
        ),
      ),
    );
  }
}
