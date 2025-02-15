import '../../../core/helpers/exports.dart';
import '../../dashboard/views/widgets/left_menu_drawer.dart';
import 'widget/Inventory_widget.dart';

class InventoryScreen extends GetView<AuthController> {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              if (Helpers.isDesktop) const LeftMenuDrawer(),
              const InventoryWidget(),
            ],
          );
        },
      ),
    );
  }
}
