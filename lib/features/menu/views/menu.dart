import 'package:vfoods/features/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/menu/views/widgets/menu_widgets.dart';
import '../../../core/helpers/exports.dart';

class MenuScreen extends GetView<MenuController> {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              if (Helpers.isDesktop) const LeftMenuDrawer(),
              const MenuWidget(),
            ],
          );
        },
      ),
      floatingActionButton: ActionButtonWidget(
        onPressed: () {
          Get.to(() => const AddMenuScreen());
        },
        buttonText: AppStrings.addMenu,
      ),
    );
  }
}
