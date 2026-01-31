import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_widget.dart';

import '../../../../core/helpers/exports.dart';

class AdminDashboardScreen extends GetView<DashboardController> {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 700;
          return DashboardWidget(isDesktop: isDesktop);
        },
      ),
    );
  }
}
