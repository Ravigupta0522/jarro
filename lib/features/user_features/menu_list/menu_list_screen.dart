import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/user_features/user_order_controller.dart';

class MenuListScreen extends GetView<UserOrderController> {
  const MenuListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User app"),
      ),
    );
  }
}
