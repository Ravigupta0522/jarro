import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu_contant.dart';

class AddMenuScreen extends GetView<CategoriesController> {
  const AddMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(body: LayoutBuilder(
      builder: (context, constrainxts) {
        return const AddMenuContent();
      },
    ));
  }
}
