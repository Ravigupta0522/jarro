import '../../../../../core/helpers/exports.dart';

class LeftLoginBanner extends GetView<AuthController> {
  const LeftLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Helpers.height,
        decoration: const BoxDecoration(color: AppColors.white),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: Helpers.height - 45,
              child: Obx(() {
                final imageUrl = controller.banners.value?.login;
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
