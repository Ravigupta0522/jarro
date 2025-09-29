import 'package:vfoods/features/admin/settings/views/settings_widget.dart';

import '../../../../core/helpers/exports.dart';

class SettingScreen extends GetView<AuthController> {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SettinsWidget();
        },
      ),
    );
  }
}
