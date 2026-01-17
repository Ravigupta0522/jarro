import '../../../../../core/helpers/exports.dart';

class LeftLoginBanner extends GetView<AuthController> {
  const LeftLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Obx(() {
        final imageUrl = controller.banners.value?.login;

        return Container(
          height: Helpers.height,
          decoration: BoxDecoration(
            color: AppColors.white,
            image: (imageUrl != null && imageUrl.isNotEmpty)
                ? DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                    alignment: Alignment.center, // ✅ image proper center
                  )
                : null,
          ),
        );
      }),
    );
  }
}
