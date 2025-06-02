import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/socket_service.dart';

class AppBarProfileIcon extends GetView<SocketService> {
  const AppBarProfileIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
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
                backgroundColor:
                    controller.isConnected() ? AppColors.green : AppColors.red,
              )),
        ),
      ],
    );
  }
}
