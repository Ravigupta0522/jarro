import 'package:vfoods/features/orders/admin_order_controller.dart';
import 'package:vfoods/features/orders/views/widgets/admin_orders_widgets.dart';
import '../../../core/helpers/exports.dart';

class OrdersScreen extends GetView<AdminOrderController> {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminOrdersWidgets();
        },
      ),
    );
  }
}
