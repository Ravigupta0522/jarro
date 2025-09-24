import 'package:vfoods/features/admin/admin_profile/widget/admin_profile_widget.dart';

import '../../../../core/helpers/exports.dart';

class AdminProfileScreen extends GetView<AuthController> {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return AdminProfileWidget();
        },
      ),
    );
  }
}
