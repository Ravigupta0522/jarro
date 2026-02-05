import '../../../../../core/helpers/exports.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/settings_card.dart';

class AdminSupportScreen extends StatelessWidget {
  const AdminSupportScreen({super.key});

  // Admin contact info
  final String supportPhone = AppStrings.supportPhone;
  final String supportEmail = AppStrings.supportEmail;
  final String whatsappNumber = AppStrings.whatsappNumber;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Helpers.isDesktop;

    return AppScaffold(
      backgroundColor: AppColors.white,
      appBar: !isDesktop
          ? AppBar(
              backgroundColor: AppColors.white,
              elevation: 0,
              leading: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back, color: AppColors.primary),
              ),
              title: const Text(
                AppStrings.settingsHeader,
                style: f16BoldGrey,
              ),
              centerTitle: true,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.person,
                        color: AppColors.primary, size: 20),
                  ),
                ),
              ],
            )
          : null,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Helpers.isDesktop ? 40 : 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 1000 : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Section
                        _buildHeader(),
                        verticalSpace30,
                        // ... rest of the content
                        // Contact Cards Section
                        if (constraints.maxWidth > 1100)
                          _buildDesktopContactCards()
                        else
                          _buildMobileContactCards(),

                        verticalSpace30,

                        // FAQ Section
                        _buildFaqSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: AppColors.white,
                size: 24,
              ),
            ),
            horizontalSpace16,
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.customerSupport,
                    style: f20BoldBlack,
                  ),
                  SizedBox(height: 4),
                  Text(
                    AppStrings.help247,
                    style: f12RegularGrey,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopContactCards() {
    return Row(
      children: [
        Expanded(
          child: _buildContactCard(
            icon: Icons.phone_rounded,
            title: AppStrings.phoneSupport,
            subtitle: supportPhone,
            description: AppStrings.callUsAnytime,
            gradient: const LinearGradient(
              colors: [AppColors.green, AppColors.successGreen],
            ),
            onTap: () => _makePhoneCall(),
          ),
        ),
        horizontalSpace20,
        Expanded(
          child: _buildContactCard(
            icon: Icons.chat_bubble_rounded,
            title: AppStrings.whatsAppChat,
            subtitle: '+$whatsappNumber',
            description: AppStrings.quickResponseWhatsApp,
            gradient: const LinearGradient(
              colors: [Color(0xFF25D366), Color(0xFF128C7E)],
            ),
            onTap: () => _openWhatsApp(),
          ),
        ),
        horizontalSpace20,
        Expanded(
          child: _buildContactCard(
            icon: Icons.email_rounded,
            title: AppStrings.emailSupport,
            subtitle: supportEmail,
            description: AppStrings.sendDetailedQueries,
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.darkBlue],
            ),
            onTap: () => _sendEmail(),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileContactCards() {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      // Calculate aspect ratio to maintain roughly 105px height
      // itemWidth = (width - crossAxisSpacing) / 2
      // aspectRatio = itemWidth / targetHeight
      final itemWidth = (width - 12) / 2;
      const targetHeight = 145.0;
      final ratio = itemWidth / targetHeight;

      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: ratio,
        children: [
          _buildContactCard(
            icon: Icons.phone_rounded,
            title: AppStrings.phone,
            subtitle: supportPhone,
            description: AppStrings.callUsAnytimeShort,
            gradient: const LinearGradient(
              colors: [AppColors.green, AppColors.successGreen],
            ),
            onTap: () => _makePhoneCall(),
            isGrid: true,
          ),
          _buildContactCard(
            icon: Icons.chat_bubble_rounded,
            title: AppStrings.whatsApp,
            subtitle: AppStrings.chatNow,
            description: AppStrings.quickResponse,
            gradient: const LinearGradient(
              colors: [Color(0xFF25D366), Color(0xFF128C7E)],
            ),
            onTap: () => _openWhatsApp(),
            isGrid: true,
          ),
          _buildContactCard(
            icon: Icons.email_rounded,
            title: AppStrings.email,
            subtitle: AppStrings.sendMail,
            description: AppStrings.detailedQueries,
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.darkBlue],
            ),
            onTap: () => _sendEmail(),
            isGrid: true,
          ),
        ],
      );
    });
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required Gradient gradient,
    required VoidCallback onTap,
    bool isGrid = false,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: SettingsCard(
          borderWidth: 0,
          child: isGrid
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8), // Reduced padding
                          decoration: BoxDecoration(
                            gradient: gradient,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: gradient.colors.first.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            icon,
                            color: AppColors.white,
                            size: 18, // Reduced icon size
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: AppColors.grey600,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4), // Reduced spacing
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: f14BoldBlack,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: f10RegularGrey, // Smaller font
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: f10RegularGrey.copyWith(
                              fontSize: 9), // Even smaller
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: gradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: gradient.colors.first.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            icon,
                            color: AppColors.white,
                            size: 24,
                          ),
                        ),
                        horizontalSpace12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: f16BoldBlack,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: f12RegularGrey,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: AppColors.grey600,
                        ),
                      ],
                    ),
                    verticalSpace12,
                    Text(
                      description,
                      style: f14RegularGrey,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildFaqSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.quiz_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            horizontalSpace12,
            const Text(
              AppStrings.frequentlyAskedQuestions,
              style: f20BoldBlack,
            ),
          ],
        ),
        verticalSpace20,
        ..._buildFaqList(),
      ],
    );
  }

  List<Widget> _buildFaqList() {
    final faqs = [
      {
        "q": AppStrings.faqUpdateQrUpi,
        "a": AppStrings.faqUpdateQrUpiAnswer,
        "icon": Icons.qr_code_2_rounded,
      },
      {
        "q": AppStrings.faqViewPayments,
        "a": AppStrings.faqViewPaymentsAnswer,
        "icon": Icons.payment_rounded,
      },
      {
        "q": AppStrings.faqTechnicalIssues,
        "a": AppStrings.faqTechnicalIssuesAnswer,
        "icon": Icons.bug_report_rounded,
      },
      {
        "q": AppStrings.faqManageMenu,
        "a": AppStrings.faqManageMenuAnswer,
        "icon": Icons.restaurant_menu_rounded,
      },
      {
        "q": AppStrings.faqOrderHistory,
        "a": AppStrings.faqOrderHistoryAnswer,
        "icon": Icons.history_rounded,
      },
      {
        "q": AppStrings.faqCustomerComplaints,
        "a": AppStrings.faqCustomerComplaintsAnswer,
        "icon": Icons.feedback_rounded,
      },
    ];

    return faqs.map((faq) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.grey300,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Theme(
          data: ThemeData(
            dividerColor: Colors.transparent,
            splashColor: AppColors.primary.withOpacity(0.05),
          ),
          child: ExpansionTile(
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                faq['icon'] as IconData,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            title: Text(
              faq['q'] as String,
              style: f14BoldBlack,
            ),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.grey300,
                    width: 1,
                  ),
                ),
                child: Text(
                  faq['a'] as String,
                  style: f14RegularBlack.copyWith(height: 1.5),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  // Contact Methods
  Future<void> _makePhoneCall() async {
    final telUrl = Uri.parse("tel:$supportPhone");
    if (await canLaunchUrl(telUrl)) {
      await launchUrl(telUrl);
    } else {
      Get.snackbar(
        AppStrings.error,
        AppStrings.couldNotInitiateCall,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
      );
    }
  }

  Future<void> _openWhatsApp() async {
    final whatsappUrl = Uri.parse("https://wa.me/$whatsappNumber");
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        AppStrings.error,
        AppStrings.couldNotOpenWhatsApp,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
      );
    }
  }

  Future<void> _sendEmail() async {
    final emailUrl = Uri.parse(
        "mailto:$supportEmail?subject=${Uri.encodeComponent(AppStrings.emailSubject)}&body=${Uri.encodeComponent(AppStrings.emailBody)}");
    if (await canLaunchUrl(emailUrl)) {
      await launchUrl(emailUrl);
    } else {
      Get.snackbar(
        AppStrings.error,
        AppStrings.couldNotOpenEmail,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
      );
    }
  }
}
