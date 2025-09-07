import '../../../../../core/helpers/exports.dart';

class LeftForgotPasswordBanner extends GetView<AuthController> {
  const LeftForgotPasswordBanner({super.key});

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
              height: Helpers.height - 45,
              child: Obx(() {
                final imageUrl = controller.banners.value?.forgotPassword;
                return imageUrl != null
                    ? Image.network(imageUrl, fit: BoxFit.contain)
                    : UnconstrainedBox(
                        child: Center(
                          child: Helpers.getLoadingWidget(),
                        ),
                      );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
