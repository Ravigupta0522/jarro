import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/gen/assets.gen.dart';

import '../../../../core/helpers/exports.dart';

class LeftForgotPAsswordBanner extends StatelessWidget {
  const LeftForgotPAsswordBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Helpers.height,
        margin: const EdgeInsets.only(right: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: Helpers.height - 40,
              child: Image.asset(Assets.icons.forgotPasswordBanner.path),
            ),
          ],
        ),
      ),
    );
  }
}
