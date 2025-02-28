import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/categories/categories_controller.dart';
import 'package:vfoods/features/categories/views/widgets/add_category_content.dart';

class AddCategoriesScreen extends GetView<CategoriesController> {
  const AddCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(body: LayoutBuilder(
      builder: (context, constraints) {
        return const AddCategoryContent();
      },
    ));
  }
}
