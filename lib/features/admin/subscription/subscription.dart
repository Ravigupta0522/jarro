import 'package:vfoods/features/admin/subscription/view/widgets/subscription_card.dart';
import '../../../../core/helpers/exports.dart';

class SubscriptionScreen extends GetView<AuthController> {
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
