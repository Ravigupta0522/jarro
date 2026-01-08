import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/features/admin/invoice/create_invoice.dart';
import 'package:vfoods/features/admin/invoice/views/invoice_preview_screen.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  const AdminOrderDetailsWidget({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return AppScaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    orderIdDateTimeHeader(),
                    const SizedBox(height: 16),
                    customerInfoAndFees(),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: invoiceActionButtons(),
            ),
          ],
        ),
      );
    });
  }

  Widget orderIdDateTimeHeader() {
    return cardWrapperBox(
      color: AppColors.primary.withOpacity(0.3),
      child: Helpers.isDesktop
          ? Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                            text: AppStrings.orderId_, style: f18BoldBlack),
                        TextSpan(
                            text: controller.selectedOrder.value?.orderNumber ??
                                '',
                            style: f18BoldBlack.copyWith(
                                color: AppColors.black54)),
                      ],
                    ),
                  ),
                ),
                verticalSpace5,
                Text(
                  Helpers.format(
                    controller.selectedOrder.value?.timeStamp?.orderedAt,
                    pattern: "dd MMM yyyy, hh:mm a",
                  ),
                  style: f15RegularBlack,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                          text: AppStrings.orderId_, style: f18BoldBlack),
                      TextSpan(
                          text:
                              controller.selectedOrder.value?.orderNumber ?? '',
                          style:
                              f18BoldBlack.copyWith(color: AppColors.black54)),
                    ],
                  ),
                ),
                verticalSpace5,
                Text(
                  Helpers.format(
                    controller.selectedOrder.value?.timeStamp?.orderedAt,
                    pattern: "dd MMM yyyy, hh:mm a",
                  ),
                  style: f15RegularBlack,
                ),
              ],
            ),
    );
  }

  Widget customerInfoAndFees() {
    if (Helpers.isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: customerInfoAndItemsRow()),
          horizontalSpace15,
          Expanded(child: chargesWithProgressRow()),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          customerInfoAndItemsRow(),
          verticalSpace15,
          chargesWithProgressRow(),
        ],
      );
    }
  }

  Widget customerInfoAndItemsRow() {
    return Column(
      children: [
        customerInfo(),
        verticalSpace10,
        orderItems(),
        verticalSpace10,
        specialInstructions(),
      ],
    );
  }

  Widget customerInfo() {
    final user = controller.selectedOrder.value?.user;
    return cardWrapperBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.customerInfo, style: f15BoldPrimary),
          verticalSpace5,
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(text: AppStrings.name_, style: f14BoldBlack60),
                TextSpan(
                    text: user?.name?.capitalizeFirstLetter() ?? '',
                    style: f14BoldGrey400),
              ],
            ),
          ),
          verticalSpace5,
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(text: AppStrings.mobile_, style: f14BoldBlack60),
                TextSpan(text: user?.mobile ?? '', style: f14BoldGrey400),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget orderItems() {
    // Controllers map (row index ke liye)
    final Map<int, TextEditingController> quantityControllers = {};

    final items = controller.selectedOrder.value?.items ?? [];

    return cardWrapperBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.orderItems, style: f15BoldPrimary),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
            },
            border: const TableBorder.symmetric(
              inside: BorderSide(color: AppColors.grey600),
            ),
            children: [
              TableRow(
                children: [
                  _tableCell(AppStrings.items, isHeader: true),
                  _tableCell('Variant', isHeader: true),
                  _tableCell(AppStrings.quantity, isHeader: true),
                  _tableCell(AppStrings.subtotalTable, isHeader: true),
                ],
              ),
              // Data Rows
              for (int i = 0; i < items.length; i++)
                TableRow(
                  children: [
                    // Item name → readonly
                    _tableCell(items[i].menuItemId?.name ?? ''),
                    // Variant label → readonly
                    _tableCell(
                      items[i].variantLabel?.capitalizeFirstLetter() ?? '-',
                    ),
                    // Quantity → editable TextField
                    SizedBox(
                      width: 60,
                      child: TextField(
                        controller: quantityControllers[i] ??=
                            TextEditingController(
                          text: "${items[i].quantity ?? 0}",
                        ),
                        style: f16BoldGrey,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    // Subtotal → readonly
                    _tableCell(
                        "₹${(items[i].quantity ?? 0) * (items[i].priceAtOrderTime ?? 0)}"),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8.0),
      child: Text(
        text,
        style: isHeader ? f14SemiboldBlack : f14RegularGrey,
        maxLines: 5,
        overflow: TextOverflow.visible,
        softWrap: true,
      ),
    );
  }

  Widget specialInstructions() {
    final instructions =
        controller.selectedOrder.value?.specialInstructions ?? '';
    return cardWrapperBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.specialInstructions, style: f15BoldPrimary),
          verticalSpace5,
          Text("-> $instructions", style: f14RegularGrey),
        ],
      ),
    );
  }

  Widget chargesWithProgressRow() {
    final charges = controller.selectedOrder.value?.charges;
    final totalAmount = charges?.grandTotal ?? 0;

    return Column(
      children: [
        cardWrapperBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(AppStrings.charges, style: f15BoldPrimary),
              chargeRow(AppStrings.subtotal, "₹${charges?.subTotal ?? 0}"),
              if (charges?.appliedCharges != null &&
                  charges!.appliedCharges!.isNotEmpty)
                ...charges.appliedCharges!.map((charge) {
                  // Format charge name with value
                  String chargeLabel = charge.name ?? '';
                  if (charge.type == 'percentage') {
                    chargeLabel += ' (${charge.value}%)';
                  }
                  return chargeRow(
                    chargeLabel,
                    "₹${charge.amount?.toStringAsFixed(2) ?? '0.00'}",
                  );
                }),
              chargeRow(AppStrings.discount, "-₹${charges?.discount ?? 0}"),
              const Divider(),
              chargeRow(AppStrings.grandTotal, "₹$totalAmount", isBold: true),
            ],
          ),
        ),
        verticalSpace10,
        OrderStatusProgress(),
      ],
    );
  }

  Widget invoiceActionButtons() {
    return Obx(() {
      final order = controller.selectedOrder.value;
      final hasInvoice = order?.invoiceId?.isNotEmpty ?? false;

      if (hasInvoice) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: PrimaryButton(
                onPressed: () async {
                  if (order == null) return;

                  try {
                    // Show loading
                    Get.dialog(
                      const Center(child: CircularProgressIndicator()),
                      barrierDismissible: false,
                    );

                    // Use parent order ID if it exists, otherwise use current order ID
                    final orderIdToCheck = order.parentOrderId ?? order.id;

                    // Fetch invoice using getInvoices API
                    final response = await controller.apiService.getInvoices(
                      userName: order.user?.name,
                      userMobile: order.user?.mobile,
                      page: 1,
                      limit: 10,
                    );

                    Get.back(); // Close loading

                    // Check if invoice exists in response
                    if (response.data != null && response.data!.isNotEmpty) {
                      final matchingInvoice = response.data!.firstWhere(
                        (invoice) => invoice.parentOrderId == orderIdToCheck,
                        orElse: () => response.data!.first,
                      );

                      if (matchingInvoice.parentOrderId == orderIdToCheck) {
                        // Convert Datum to Invoice using JSON
                        final invoice =
                            Invoice.fromJson(matchingInvoice.toJson());

                        // Convert to CreateInvoicesResponse format for preview
                        final invoiceResponse = CreateInvoicesResponse(
                          message: 'Invoice fetched successfully',
                          invoice: invoice,
                        );

                        // Navigate directly to preview screen
                        Get.to(
                          () => AdminInvoicePreviewScreen(
                            invoiceResponse: invoiceResponse,
                          ),
                          binding: BindingsBuilder.put(
                              () => AdminInvoiceController()),
                        );
                      } else {
                        Helpers.showSnackBar('Invoice not found');
                      }
                    } else {
                      Helpers.showSnackBar('Invoice not found');
                    }
                  } catch (e, stackTrace) {
                    Get.back(); // Close loading
                    ErrorHandler.handleError(e, stackTrace: stackTrace);
                  }
                },
                text: AppStrings.invoicePreview,
                backgroundColor: AppColors.green,
              ),
            ),
          ],
        );
      }

      // Show create invoice buttons if no invoice exists
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: PrimaryButton(
              onPressed: () {
                if (order != null) {
                  Get.to(
                    () => CreateInvoiceScreen(),
                    binding:
                        BindingsBuilder.put(() => AdminInvoiceController()),
                    arguments: order,
                  );
                }
              },
              text: AppStrings.generateInvoice,
            ),
          ),
          horizontalSpace16,
          Expanded(
            child: OutlinedPrimaryButton(
              onPressed: () {
                if (order != null) {
                  Get.to(
                    () => CreateInvoiceScreen(),
                    binding:
                        BindingsBuilder.put(() => AdminInvoiceController()),
                    arguments: order,
                  );
                }
              },
              text: AppStrings.generateAndShare,
            ),
          ),
          horizontalSpace16,
          Expanded(
            child: PrimaryButton(
              onPressed: () {},
              text: AppStrings.generateAndPrint,
              backgroundColor: AppColors.green,
            ),
          ),
        ],
      );
    });
  }

  /// ----------------- Helpers -----------------
  Widget chargeRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: isBold ? f14SemiboldBlack : f14RegularGrey),
          Text(value, style: isBold ? f14SemiboldBlack : f14RegularGrey),
        ],
      ),
    );
  }

  Widget cardWrapperBox({required Widget child, Color? color}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: color == null ? Border.all(color: Colors.grey.shade200) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class OrderStatusProgress extends StatelessWidget {
  final AdminOrderController controller = Get.find<AdminOrderController>();

  OrderStatusProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentStatus =
          controller.selectedOrder.value?.status ?? OrderStatus.pending;

      final steps = [
        OrderStatus.pending,
        OrderStatus.preparing,
        OrderStatus.ready,
        OrderStatus.delivered,
      ];

      // Only show completed step if the order is actually completed
      if (currentStatus == OrderStatus.completed) {
        steps.add(OrderStatus.completed);
      }

      final currentIndex = steps.indexOf(currentStatus);
      final hasInvoice =
          controller.selectedOrder.value?.invoiceId?.isNotEmpty ?? false;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.timeline, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Text(AppStrings.orderProgress, style: f16BoldPrimary),
                if (hasInvoice) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.lock, color: Colors.orange, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '(Locked)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            // Progress bar
            Opacity(
              opacity: hasInvoice ? 0.6 : 1.0,
              child: Row(
                children: List.generate(steps.length, (index) {
                  final isLast = index == steps.length - 1;
                  final isActive = index <= currentIndex;
                  final step = steps[index];

                  return Expanded(
                    child: Row(
                      children: [
                        // Step circle
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              // Prevent updates if order is locked (invoice exists or already completed)
                              if (hasInvoice ||
                                  currentStatus == OrderStatus.completed) {
                                return;
                              }

                              await controller.updateOrderStatus(
                                controller.selectedOrder.value?.id ?? "",
                                step,
                              );
                            },
                            child: MouseRegion(
                              cursor: (hasInvoice ||
                                      currentStatus == OrderStatus.completed ||
                                      step == OrderStatus.completed)
                                  ? SystemMouseCursors.forbidden
                                  : SystemMouseCursors.click,
                              child: Column(
                                children: [
                                  // Circle
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isActive
                                          ? AppColors.primary
                                          : Colors.grey.shade200,
                                      border: Border.all(
                                        color: isActive
                                            ? AppColors.primary
                                            : Colors.grey.shade300,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      index < currentIndex
                                          ? Icons.check
                                          : _getStepIcon(step),
                                      color: isActive
                                          ? Colors.white
                                          : Colors.grey.shade400,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Label
                                  Text(
                                    step.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isActive
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isActive
                                          ? AppColors.primary
                                          : Colors.grey.shade600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Connecting line
                        if (!isLast)
                          Expanded(
                            child: Container(
                              height: 2,
                              margin: const EdgeInsets.only(bottom: 30),
                              color: isActive
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      );
    });
  }

  IconData _getStepIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.ready:
        return Icons.done_all;
      case OrderStatus.delivered:
        return Icons.table_bar;
      case OrderStatus.completed:
        return Icons.verified_user;
      default:
        return Icons.circle;
    }
  }
}
