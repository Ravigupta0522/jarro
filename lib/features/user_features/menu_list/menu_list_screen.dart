import 'package:vfoods/core/helpers/exports.dart';

class MenuListScreen extends GetView<DashboardController> {
  const MenuListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User app"),
      ),
      body: Center(
        child: Text("user app found qr data ${controller.prmData}"),
      ),
    );
  }
}
