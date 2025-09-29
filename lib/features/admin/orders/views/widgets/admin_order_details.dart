import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/create_invoice.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  const AdminOrderDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  orderIdDateTimeHeader(),
                  verticalSpace10,
                  customerInfoAndFees(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: invoiceActionButtons(),
          ),
        ],
      ),
    );
  }

  Widget orderIdDateTimeHeader() {
    return cardWrapperBox(
      color: AppColors.primary.withOpacity(0.3),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                      text: AppStrings.orderId_, style: f18BoldBlack),
                  TextSpan(
                      text: controller.selectedOrder.value?.orderNumber ?? '',
                      style: f18BoldBlack.copyWith(color: AppColors.black54)),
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
      ),
    );
  }

  Widget customerInfoAndFees() {
    if (Helpers.isDesktop) {
      // Desktop me side by side
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: customerInfoAndItemsRow()),
          horizontalSpace15,
          Expanded(child: chargesWithProgressRow()),
        ],
      );
    } else {
      // Phone me upper neeche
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
            },
            border: const TableBorder.symmetric(
              inside: BorderSide(color: AppColors.grey600),
            ),
            children: [
              TableRow(
                children: [
                  _tableCell(AppStrings.items, isHeader: true),
                  _tableCell(AppStrings.quantity, isHeader: true),
                  _tableCell(AppStrings.subtotalTable, isHeader: true),
                ],
              ),
              ...controller.selectedOrder.value?.items?.map((item) {
                    final name = item.menuItemId?.name ?? '';
                    final qty = item.quantity ?? 0;
                    final price = item.priceAtOrderTime ?? 0;
                    return TableRow(
                      children: [
                        _tableCell(name),
                        _tableCell("$qty"),
                        _tableCell("₹${qty * price}"),
                      ],
                    );
                  }).toList() ??
                  [],
            ],
          ),
        ],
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
              chargeRow(AppStrings.tax, "₹${charges?.taxes ?? 0}"),
              chargeRow(AppStrings.discount, "₹${charges?.discount ?? 0}"),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: PrimaryButton(
            onPressed: () {
              Get.to(() => const CreateInvoiceScreen(),
                  binding: BindingsBuilder.put(() => InvoiceController()));
            },
            text: AppStrings.generateInvoice,
          ),
        ),
        horizontalSpace16,
        Expanded(
          child: OutlinedPrimaryButton(
            onPressed: () {},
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

  Widget _tableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5.0),
      child: AutoSizeText(
        text,
        style: isHeader ? f14SemiboldBlack : f14RegularGrey,
        maxLines: 2,
        minFontSize: text.length > 20 ? 8 : 12,
        maxFontSize: text.length > 20 ? 12 : 14,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget cardWrapperBox({required Widget child, Color? color}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.grey300),
        borderRadius: BorderRadius.circular(12),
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
    final steps = [
      OrderStatus.pending,
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.delivered,
    ];

    return Obx(() {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.grey300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.orderProgress, style: f15BoldPrimary),
            verticalSpace10,
            Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: List.generate(
                    steps.length - 1,
                    (index) => Expanded(
                      child: Container(height: 4, color: AppColors.grey300),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(
                    steps.length - 1,
                    (index) => Expanded(
                      child: Container(
                        height: 4,
                        color: index <
                                steps.indexOf(
                                  controller.selectedOrder.value?.status ??
                                      OrderStatus.pending,
                                )
                            ? AppColors.green
                            : AppColors.grey300,
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: steps.map((step) {
                    final index = steps.indexOf(step);
                    final isActive = index <=
                        steps.indexOf(
                          controller.selectedOrder.value?.status ??
                              OrderStatus.pending,
                        );

                    return GestureDetector(
                      onTap: () => controller.updateOrderStatus(
                        controller.selectedOrder.value?.id ?? "",
                        step,
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor:
                                isActive ? AppColors.green : AppColors.grey400,
                            child: const Icon(Icons.check,
                                color: Colors.white, size: 16),
                          ),
                          verticalSpace5,
                          Text(
                            step.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isActive
                                  ? AppColors.green
                                  : AppColors.grey400,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
