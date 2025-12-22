import '../../../../../core/helpers/exports.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminSupportScreen extends StatelessWidget {
  const AdminSupportScreen({super.key});

  // Admin contact info
  final String supportPhone = "+917905539159";
  final String supportEmail = "atin79055@gmail.com";
  final String whatsappNumber = "917905539159";

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;
    final contentWidth = isDesktop ? screenWidth * 0.5 : double.infinity;

    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: SizedBox(
                  width: contentWidth,
                  child: AnimatedShimmer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(AppStrings.customerSupport,
                            style: f24BoldBlack),
                        verticalSpace20,
                        Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(AppStrings.needHelp,
                                    style: f18BoldBlack),
                                verticalSpace8,
                                const Text(AppStrings.supportDescription,
                                    style: f14RegularBlack),
                                verticalSpace15,
                                if (!isDesktop)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: PrimaryButton(
                                          text: AppStrings.chat,
                                          onPressed: () async {
                                            final whatsappUrl = Uri.parse(
                                                "https://wa.me/$whatsappNumber");
                                            if (await canLaunchUrl(
                                                whatsappUrl)) {
                                              await launchUrl(whatsappUrl,
                                                  mode: LaunchMode
                                                      .externalApplication);
                                            } else {
                                              Get.snackbar("Error",
                                                  "Could not open WhatsApp");
                                            }
                                          },
                                          rightIcon: Icons.chat_bubble_outline,
                                        ),
                                      ),
                                      horizontalSpace10,
                                      Expanded(
                                        child: PrimaryButton(
                                          text: AppStrings.call,
                                          onPressed: () async {
                                            final telUrl =
                                                Uri.parse("tel:$supportPhone");
                                            if (await canLaunchUrl(telUrl)) {
                                              await launchUrl(telUrl);
                                            } else {
                                              Get.snackbar("Error",
                                                  "Could not initiate call");
                                            }
                                          },
                                          rightIcon: Icons.phone_outlined,
                                        ),
                                      ),
                                      horizontalSpace10,
                                      Expanded(
                                        child: PrimaryButton(
                                          text: AppStrings.emailText,
                                          onPressed: () async {
                                            final emailUrl = Uri.parse(
                                                "mailto:$supportEmail?subject=Admin%20Support&body=Hello,");
                                            if (await canLaunchUrl(emailUrl)) {
                                              await launchUrl(emailUrl);
                                            } else {
                                              Get.snackbar("Error",
                                                  "Could not open email client");
                                            }
                                          },
                                          rightIcon: Icons.email_outlined,
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  // Desktop: show RichText details
                                  RichText(
                                    text: TextSpan(
                                      style: f14RegularBlack,
                                      children: [
                                        const TextSpan(
                                            text: "📞 ${AppStrings.call}: ",
                                            style: f16BoldBlack),
                                        TextSpan(
                                            text: supportPhone,
                                            style: f14BoldGrey),
                                        const TextSpan(text: "\n\n"),
                                        const TextSpan(
                                            text: "💬 WhatsApp: ",
                                            style: f16BoldBlack),
                                        TextSpan(
                                            text: whatsappNumber,
                                            style: f14BoldGrey),
                                        const TextSpan(text: "\n\n"),
                                        const TextSpan(
                                            text: "✉ ${AppStrings.emailText}: ",
                                            style: f16BoldBlack),
                                        TextSpan(
                                            text: supportEmail,
                                            style: f14BoldGrey),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        verticalSpace30,

                        // FAQ Section
                        const Text(AppStrings.frequentlyAskedQuestions,
                            style: f18BoldBlack),
                        verticalSpace10,

                        ..._buildFaqList(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= FAQ Builder =================
  List<Widget> _buildFaqList() {
    final faqs = [
      {
        "q": AppStrings.faqUpdateQrUpi,
        "a": AppStrings.faqUpdateQrUpiAnswer,
      },
      {
        "q": AppStrings.faqViewPayments,
        "a": AppStrings.faqViewPaymentsAnswer,
      },
      {
        "q": AppStrings.faqTechnicalIssues,
        "a": AppStrings.faqTechnicalIssuesAnswer,
      },
      {
        "q": AppStrings.faqManageMenu,
        "a": AppStrings.faqManageMenuAnswer,
      },
      {
        "q": AppStrings.faqOrderHistory,
        "a": AppStrings.faqOrderHistoryAnswer,
      },
      {
        "q": AppStrings.faqCustomerComplaints,
        "a": AppStrings.faqCustomerComplaintsAnswer,
      },
    ];

    return faqs.map((faq) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          color: Colors.white,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Row(
            children: [
              const Icon(Icons.help_outline,
                  size: 20, color: AppColors.primary),
              horizontalSpace8,
              Expanded(
                child: Text(
                  faq['q']!,
                  style: f14BoldBlack,
                ),
              ),
            ],
          ),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                faq['a']!,
                style: f14RegularGrey,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
