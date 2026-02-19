import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import 'package:vfoods/features/admin/analytics/views/analytics_widget.dart';

import '../../../core/helpers/exports.dart';

class AnalyticsScreen extends GetView<AnalyticsController> {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AnalyticsWidget();
        },
      ),
    );
  }
}
