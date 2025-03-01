import '../../../core/helpers/exports.dart';
import 'widget/inventory_widget.dart';

class InventoryScreen extends GetView<AuthController> {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const InventoryWidget();
        },
      ),
    );
  }
}
