import 'package:vfoods/features/dashboard/views/widgets/left_menu_drawer.dart';
import 'package:vfoods/features/tables/tables_controller.dart';
import 'package:vfoods/features/tables/views/widgets/tables_widget.dart';
import '../../../core/helpers/exports.dart';

class TablesScreen extends GetView<TablesController> {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      // appBar: Helpers.isMobile ? AppBar() : null,

      // drawer: Helpers.isMobile
      //     ? const Drawer(
      //         child:
      //       )
      //     : null,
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
    );
  }
}
