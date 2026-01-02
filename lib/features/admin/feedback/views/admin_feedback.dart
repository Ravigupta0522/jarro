import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/features/admin/feedback/views/widgets/feedback_widgets.dart';
import '../../../../core/helpers/exports.dart';

class AdminFeedbackScreen extends GetView<AdminFeedbackController> {
  const AdminFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminFeedbackWidgets();
        },
      ),
    );
  }
}
