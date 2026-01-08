import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/widgets/add_table_widget.dart';

class AddTableScreen extends GetView<TablesController> {
  const AddTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) {
          await Future.delayed(const Duration(milliseconds: 300));
          controller.resetController();
        }
      },
      child: AppScaffold(body: LayoutBuilder(
        builder: (context, constraints) {
          return const AddTableContent();
        },
      )),
    );
  }
}
