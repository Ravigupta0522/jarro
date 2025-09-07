import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_widget.dart';

import '../../../../core/helpers/exports.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const DashboardWidget();
        },
      ),
    );
  }
}
