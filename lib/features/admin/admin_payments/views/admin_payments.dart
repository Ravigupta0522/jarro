import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';

import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';

class AdminPaymentsScreen extends GetView<AdminPaymentsController> {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterChips(),
                  verticalSpace20,
                  Expanded(
                    child: Obx(() {
                      if (controller.loading()) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (controller.paymentsList.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.payment_outlined,
                                size: 80,
                                color: AppColors.grey400,
                              ),
                              verticalSpace20,
                              const Text(
                                AppStrings.noPaymentsFound,
                                style: f16SemiBoldGrey,
                              ),
                            ],
                          ),
                        );
                      }

                      return _buildPaymentsList();
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildPagination(),
    );
  }

  Widget _buildFilterChips() {
    return Obx(() {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _buildFilterChip(
            label: AppStrings.allPayments,
            isSelected: controller.selectedStatus.value == null,
            onTap: () => controller.clearFilter(),
          ),
          _buildFilterChip(
            label: AppStrings.pendingVerification,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.pending,
            onTap: () => controller.filterByStatus(PaymentStatus.pending),
          ),
          _buildFilterChip(
            label: AppStrings.verified,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.verified,
            onTap: () => controller.filterByStatus(PaymentStatus.verified),
          ),
          _buildFilterChip(
            label: AppStrings.rejected,
            isSelected:
                controller.selectedStatus.value == PaymentStatus.rejected,
            onTap: () => controller.filterByStatus(PaymentStatus.rejected),
          ),
        ],
      );
    });
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.grey300,
          ),
        ),
        child: Text(
          label,
          style: isSelected ? f14SemiBoldWhite : f14SemiboldGrey,
        ),
      ),
    );
  }

  Widget _buildPaymentsList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: AppColors.primary.withOpacity(0.15)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(
                      AppColors.primary.withOpacity(0.08)),
                  headingTextStyle:
                      f16BoldBlack.copyWith(color: AppColors.primary),
                  dataRowColor:
                      MaterialStateProperty.resolveWith<Color?>((states) {
                    if (states.contains(MaterialState.hovered)) {
                      return AppColors.primary.withOpacity(0.04);
                    }
                    return null;
                  }),
                  dividerThickness: 0.7,
                  columnSpacing: constraints.maxWidth > 600 ? 24 : 12,
                  horizontalMargin: 16,
                  columns: _buildColumns(),
                  rows: controller.paymentsList
                      .map((payment) => _buildRow(payment))
                      .toList(),
                  dataTextStyle: f14RegularGrey,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<DataColumn> _buildColumns() {
    return const [
      DataColumn(label: Text(AppStrings.customer)),
      DataColumn(label: Text(AppStrings.table)),
      DataColumn(label: Text(AppStrings.totalAmount)),
      DataColumn(label: Text(AppStrings.submittedOn)),
      DataColumn(label: Text(AppStrings.status)),
      DataColumn(label: Text(AppStrings.screenshot)),
      DataColumn(label: Text(AppStrings.actions)),
    ];
  }

  DataRow _buildRow(PaymentSubmission payment) {
    return DataRow(
      cells: [
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(payment.user?.name ?? 'N/A', style: f14SemiboldBlack),
              Text(payment.user?.mobile ?? 'N/A', style: f12RegularGrey),
            ],
          ),
        ),
        DataCell(Text(payment.tableId?.tableNumber ?? 'N/A')),
        DataCell(Text('${AppStrings.rupee}${payment.amount ?? 0}')),
        DataCell(
          Text(
            payment.submittedAt != null
                ? DateFormat('dd MMM yyyy, hh:mm a')
                    .format(payment.submittedAt!)
                : 'N/A',
          ),
        ),
        DataCell(_buildStatusChip(payment.status)),
        DataCell(
          payment.screenshotUrl != null
              ? InkWell(
                  onTap: () => _showScreenshotDialog(
                    payment.screenshotUrl!,
                    payment.comments,
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(AppStrings.viewScreenshot,
                        style: f12BoldPrimary),
                  ),
                )
              : const Text('N/A'),
        ),
        DataCell(
          payment.status == 'pending_verification'
              ? Row(
                  children: [
                    _buildActionButton(
                        label: AppStrings.accept,
                        color: AppColors.green,
                        icon: Icons.check_circle_outline,
                        onTap: () => {}),
                    horizontalSpace10,
                    _buildActionButton(
                      label: AppStrings.reject,
                      color: AppColors.red,
                      icon: Icons.cancel_outlined,
                      onTap: () {},
                    ),
                  ],
                )
              : Text(
                  payment.status == 'verified'
                      ? AppStrings.verified
                      : AppStrings.rejected,
                  style: TextStyle(
                    color: payment.status == 'verified'
                        ? AppColors.green
                        : AppColors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.5)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      icon: Icon(icon, size: 16),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildStatusChip(String? status) {
    Color bgColor;
    Color textColor;
    String displayText;

    switch (status) {
      case 'pending_verification':
        bgColor = AppColors.orange.withOpacity(0.1);
        textColor = AppColors.orange;
        displayText = AppStrings.pendingVerification;
        break;
      case 'verified':
        bgColor = AppColors.green.withOpacity(0.1);
        textColor = AppColors.green;
        displayText = AppStrings.verified;
        break;
      case 'rejected':
        bgColor = AppColors.red.withOpacity(0.1);
        textColor = AppColors.red;
        displayText = AppStrings.rejected;
        break;
      default:
        bgColor = AppColors.grey200;
        textColor = AppColors.grey600;
        displayText = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage.value,
        currentPage: controller.currentPage.value,
        totalItem: controller.totalItem.value,
        limit: controller.limit.value,
        onPageChanged: (page) => controller.onPageChanged(page),
      );
    });
  }

  void _showScreenshotDialog(String imageUrl, String? comments) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: Get.width > 600 ? 500 : Get.width * 0.9,
            maxHeight: Get.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      AppStrings.screenshot,
                      style: f18BoldBlack,
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Text('Failed to load image'),
                              );
                            },
                          ),
                        ),
                      ),
                      if (comments != null && comments.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Comments",
                                style: f14SemiboldBlack,
                              ),
                              verticalSpace4,
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.grey100,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.grey200),
                                ),
                                child: Text(
                                  comments,
                                  style: f14RegularGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
