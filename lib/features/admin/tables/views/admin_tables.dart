import 'package:vfoods/features/admin/tables/admin_tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/admin_tables_content.dart';
import '../../../../core/helpers/exports.dart';

class TablesScreen extends GetView<AdminTablesController> {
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
