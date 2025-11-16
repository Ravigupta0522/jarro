import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/add_table_widget.dart';

class AddTableScreen extends GetView<TablesController> {
  const AddTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(body: LayoutBuilder(
      builder: (context, constraints) {
        return const AddTableContent();
      },
    ));
  }
}
