import 'package:vfoods/core/common/widgets/action_button_widget.dart';
import 'package:vfoods/features/categories/categories_controller.dart';
import 'package:vfoods/features/categories/views/widgets/categories_widget.dart';
import 'package:vfoods/features/dashboard/views/widgets/left_menu_drawer.dart';
import '../../../core/helpers/exports.dart';

class CategoriesScreen extends GetView<CategoriesController> {
  const CategoriesScreen({super.key});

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
              const CategoriesWidget(),
            ],
          );
        },
      ),
      floatingActionButton: ActionButtonWidget(
        onPressed: () {},
        buttonText: AppStrings.addCategories,
      ),
    );
  }
}
