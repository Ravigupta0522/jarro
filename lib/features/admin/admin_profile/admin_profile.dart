import 'package:vfoods/features/admin/admin_profile/admin_profile_widget.dart';

import '../../../../core/helpers/exports.dart';

class AdminProfileScreen extends GetView<AuthController> {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminProfileWidget();
        },
      ),
    );
  }
}
