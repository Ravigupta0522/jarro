import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/admin_payment_widget.dart';

import '../../../core/helpers/exports.dart';

class AdminPaymentScreen extends GetView<AdminPaymentsController> {
  const AdminPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminPaymentWidgets();
        },
      ),
    );
  }
}
