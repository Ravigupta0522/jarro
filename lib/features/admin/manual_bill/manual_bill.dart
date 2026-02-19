import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/select_table.dart';

import '../../../../core/helpers/exports.dart';

class ManualBilling extends GetView<ManualBillController> {
  const ManualBilling({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const ManualBillingTableScreen();
        },
      ),
    );
  }
}
