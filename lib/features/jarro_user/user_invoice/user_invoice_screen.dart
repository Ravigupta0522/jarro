import 'package:vfoods/features/jarro_user/user_invoice/controller/user_invoice_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoices_response.dart';

class UserInvoiceScreen extends GetView<UserInvoiceController> {
  const UserInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const UserAppBarWithDrawer(
        showBackButton: true,
        title: AppStrings.invoicePreview,
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.invoices.isEmpty) {
          return const Center(
              child: EmptyStateWidget(title: AppStrings.noInvoiceFound));
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
          itemCount: controller.invoices.length,
          itemBuilder: (context, index) {
            final invoice = controller.invoices[index];
            return _buildInvoiceCard(invoice);
          },
        );
      }),
    );
  }

  Widget _buildInvoiceCard(InvoiceData invoice) {
    // Get formatted data from controller
    final id = invoice.invoiceId ?? '';
    final date = controller.formatInvoiceDate(invoice.invoiceDate?.toString());
    final time = controller.formatInvoiceTime(invoice.invoiceDate?.toString());
    final amount = controller.formatAmount(invoice.totalAmount?.toDouble());
    final restaurantName =
        invoice.restaurantName ?? AppStrings.defaultRestaurantName;
    final restaurantAddress = invoice.restaurantAddress ?? '';
    const status = AppStrings.paid;
    controller.getStatusColor(status);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.grey200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => controller.onInvoiceCardTap(invoice),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Restaurant Header Section
                Row(
                  children: [
                    // Restaurant Logo
                    _buildRestaurantLogo(restaurantName),
                    horizontalSpace12,
                    // Restaurant Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            restaurantName,
                            style: f16BoldBlack,
                          ),
                          horizontalSpace3,
                          if (restaurantAddress.isNotEmpty)
                            Text(
                              restaurantAddress,
                              style: f12RegularGrey.copyWith(
                                color: AppColors.grey600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    const Text(
                      status,
                      style: f12BoldGreen,
                    ),
                  ],
                ),

                verticalSpace16,

                // Divider
                const Divider(
                  color: AppColors.grey600,
                  height: 1,
                ),

                verticalSpace6,

                // Invoice Number Section

                // Order Details Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('${AppStrings.invoiceNumber}: ',
                                  style: f14BoldBlack),
                              horizontalSpace5,
                              Expanded(
                                child: Text(
                                  id,
                                  style: f14BoldGrey,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          verticalSpace5,
                          Text(
                            '${AppStrings.orderPlacedOn} $date, $time',
                            style: f12BoldGrey,
                          ),
                        ],
                      ),
                    ),
                    // Amount
                    Row(
                      children: [
                        Text(
                          amount,
                          style: f16BoldBlack,
                        ),
                        horizontalSpace4,
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.grey400,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build restaurant logo widget with fallback to initial letter
  Widget _buildRestaurantLogo(String restaurantName) {
    final logoUrl = controller.buildRestaurantLogoUrl();
    final initial = controller.getRestaurantInitial(restaurantName);

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: logoUrl != null && logoUrl.isNotEmpty
            ? Image.network(
                logoUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _buildLogoFallback(initial);
                },
                errorBuilder: (context, error, stackTrace) {
                  return _buildLogoFallback(initial);
                },
              )
            : _buildLogoFallback(initial),
      ),
    );
  }

  /// Build fallback logo with restaurant initial
  Widget _buildLogoFallback(String initial) {
    return Container(
      color: AppColors.primary.withOpacity(0.1),
      child: Center(
        child: Text(
          initial,
          style: f20BoldPrimary,
        ),
      ),
    );
  }
}
