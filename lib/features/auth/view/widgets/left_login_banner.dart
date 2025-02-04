import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/gen/assets.gen.dart';

import '../../../../core/helpers/exports.dart';

class LeftLoginBanner extends StatelessWidget {
  const LeftLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Helpers.height,
        decoration: const BoxDecoration(
          color: AppColors.primary,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: Helpers.height - 40,
              child: Image.asset(
                Assets.icons.logo.path,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
