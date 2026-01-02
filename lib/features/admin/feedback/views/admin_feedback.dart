import 'package:vfoods/features/admin/feedback/views/widgets/admin_feedback_screen.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import '../../../../core/helpers/exports.dart';

class AdminFeedbackScreen extends GetView<AdminOrderController> {
  const AdminFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminFeedback();
        },
      ),
    );
  }
}
