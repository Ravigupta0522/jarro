import 'package:vfoods/features/categories/categories_controller.dart';
import 'package:vfoods/features/categories/views/add_categories.dart';
import 'package:vfoods/features/categories/views/widgets/categories_content.dart';
import '../../../core/helpers/exports.dart';

class CategoriesScreen extends GetView<CategoriesController> {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const CategoriesWidget();
        },
      ),
      floatingActionButton: ActionButtonWidget(
        onPressed: () {
          Get.to(() => const AddCategoriesScreen());
        },
        buttonText: AppStrings.addCategories,
      ),
    );
  }
}
