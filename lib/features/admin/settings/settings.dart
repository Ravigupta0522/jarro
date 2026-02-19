import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/settings/views/settings_widget.dart';

import '../../../../core/helpers/exports.dart';

class SettingScreen extends GetView<AdminProfileController> {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const AdminSetting();
        },
      ),
    );
  }
}
