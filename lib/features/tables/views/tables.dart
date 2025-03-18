import 'package:vfoods/features/tables/tables_controller.dart';
import 'package:vfoods/features/tables/views/widgets/add_table.dart';
import 'package:vfoods/features/tables/views/widgets/tables_widget.dart';
import '../../../core/helpers/exports.dart';

class TablesScreen extends GetView<TablesController> {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              if (Helpers.isDesktop) const LeftMenuDrawer(),
              const TablesWidget(),
            ],
          );
        },
      ),
      floatingActionButton: ActionButtonWidget(
        onPressed: () {
          Get.to(() => const AddTableScreen());
        },
        buttonText: AppStrings.addtables,
      ),
    );
  }
}
