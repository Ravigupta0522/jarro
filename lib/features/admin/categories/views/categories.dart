import 'package:vfoods/features/admin/categories/views/widgets/categories_widget.dart';
import '../../../../core/helpers/exports.dart';

class CategoriesScreen extends GetView<CategoriesController> {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const CategoriesWidget();
        },
      ),
    );
  }
}
