import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_widget.dart';

import '../../../../core/helpers/exports.dart';

class AdminDashboardScreen extends GetView<DashboardController> {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return DashboardWidget(isDesktop: Helpers.isDesktop);
        },
      ),
    );
  }
}
