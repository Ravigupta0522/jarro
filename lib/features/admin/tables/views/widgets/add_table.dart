import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/admin_tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/add_table_content.dart';

class AddTableScreen extends GetView<AdminTablesController> {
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
