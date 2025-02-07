import 'package:vfoods/features/dashboard/views/widgets/left_menu_drawer.dart';
import 'package:vfoods/features/product/view/widget/product_widget.dart';

import '../../../core/helpers/exports.dart';

class ProductScreen extends GetView<AuthController> {
  const ProductScreen({super.key});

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
              ProductWidget(),
            ],
          );
        },
      ),
    );
  }
}
