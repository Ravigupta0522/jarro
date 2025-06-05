import 'package:vfoods/features/menu/views/widgets/menu_widgets.dart';
import '../../../core/helpers/exports.dart';

class MenuScreen extends GetView<MenuController> {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const MenuWidget();
        },
      ),
    );
  }
}
