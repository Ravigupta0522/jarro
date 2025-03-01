import 'package:vfoods/features/analytics/views/widgets/analytics_widget.dart';
import 'package:vfoods/features/tables/tables_controller.dart';
import '../../../core/helpers/exports.dart';

class AnalyticsScreen extends GetView<TablesController> {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AnalyticsWidget();
        },
      ),
    );
  }
}
