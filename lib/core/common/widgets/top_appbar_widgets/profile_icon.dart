import 'package:vfoods/core/helpers/exports.dart';

class AppBarProfileIcon extends GetView<AdminSocketService> {
  const AppBarProfileIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform:
              isHovered ? (Matrix4.identity()..scale(1.1)) : Matrix4.identity(),
          child: Stack(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.person,
                  color: AppColors.primary,
                ),
              ),
              Positioned(
                right: 10,
                top: 0,
                child: Obx(() => CircleAvatar(
                      radius: 4,
                      backgroundColor: controller.isConnected()
                          ? AppColors.green
                          : AppColors.red,
                    )),
              ),
            ],
          ),
        );
      },
    );
  }
}
