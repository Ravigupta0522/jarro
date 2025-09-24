import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import 'package:vfoods/features/admin/subscription/view/subscription_card.dart';
import '../../../../core/helpers/exports.dart';

class SubscriptionScreen extends GetView<SubscriptionController> {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const SubscriptionCardScreen();
        },
      ),
    );
  }
}
