import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/tables_widget.dart';
import '../../../../core/helpers/exports.dart';

class TablesScreen extends GetView<TablesController> {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const TablesContent();
        },
      ),
    );
  }
}
