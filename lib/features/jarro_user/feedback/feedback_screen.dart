import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';
import 'package:vfoods/features/jarro_user/feedback/controller/feedback_controller.dart';
import 'package:vfoods/features/jarro_user/feedback/widgets/feedback_overall_rating.dart';
import 'package:vfoods/features/jarro_user/feedback/widgets/feedback_rating_section.dart';
import 'package:vfoods/features/jarro_user/feedback/widgets/feedback_text_section.dart';
import 'package:vfoods/features/jarro_user/feedback/widgets/feedback_submit_button.dart';

class FeedbackScreen extends GetView<FeedbackController> {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<FeedbackController>()) {
      Get.lazyPut(() => FeedbackController());
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.white,
        appBar: const UserAppBarWithDrawer(
          showBackButton: true,
          title: 'Rate your order',
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FeedbackOverallRating(controller: controller),
              const Divider(height: 1, thickness: 8, color: Color(0xFFF5F5F5)),
              FeedbackRatingSection(controller: controller),
              const Divider(height: 1, thickness: 8, color: Color(0xFFF5F5F5)),
              FeedbackTextSection(controller: controller),
              const SizedBox(height: 80),
            ],
          ),
        ),
        bottomNavigationBar: FeedbackSubmitButton(controller: controller),
      ),
    );
  }
}
