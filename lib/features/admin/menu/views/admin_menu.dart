import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_widgets.dart';
import '../../../../core/helpers/exports.dart';

class AdminMenuScreen extends GetView<AppMenuController> {
  const AdminMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return MenuWidget();
        },
      ),
    );
  }
}
