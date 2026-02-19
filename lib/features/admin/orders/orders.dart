import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/admin_orders_widgets.dart';
import '../../../core/helpers/exports.dart';

class OrdersScreen extends GetView<AdminOrderController> {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminOrdersScreen();
        },
      ),
    );
  }
}
