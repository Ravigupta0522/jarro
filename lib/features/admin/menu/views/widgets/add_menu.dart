import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu_contant.dart';

import 'package:vfoods/features/admin/menu/menu_controller.dart';

class AddMenuScreen extends GetView<CategoriesController> {
  const AddMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) {
          await Future.delayed(const Duration(milliseconds: 300));
          Get.find<AppMenuController>().resetController();
        }
      },
      child: AppScaffold(body: LayoutBuilder(
        builder: (context, constrainxts) {
          return const AddMenuContent();
        },
      )),
    );
  }
}
