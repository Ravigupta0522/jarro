import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';

class OrderSearchBarWidget extends StatefulWidget {
  const OrderSearchBarWidget({super.key});

  @override
  State<OrderSearchBarWidget> createState() => _OrderSearchBarWidgetState();
}

class _OrderSearchBarWidgetState extends State<OrderSearchBarWidget>
    with AutomaticKeepAliveClientMixin {
  late final AdminOrderController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<AdminOrderController>();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final spacing = Helpers.isMobile ? 6.0 : 10.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          _searchField(),
          SizedBox(width: spacing),
          _statusFilter(),
          SizedBox(width: spacing),
          _dateRangeFilter(context),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Expanded(
      child: SizedBox(
        height: 40,
        child: AppTextField(
          key: const ValueKey('order_search_field'),
          textEditingController: controller.searchController,
          focusNode: controller.searchFocusNode,
          hintText: AppStrings.searchOrders,
          suffixIcon: Icons.search,
          onTextChanged: controller.onSearch,
        ),
      ),
    );
  }

  Widget _statusFilter() {
    return Obx(() {
      final statusFilter = controller.selectedStatusFilter.value;
      return HoverWidget(
        builder: (isHovered) => PopupMenuButton<String>(
          onSelected: controller.onStatusSelected,
          itemBuilder: (_) => [
            PopupMenuItem(
              value: AppStrings.all,
              child: Text(AppStrings.all,
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: const Color(0xFF6B7280))),
            ),
            ...OrderStatus.values.map(
              (status) => PopupMenuItem(
                value: status.stringValue,
                child: Text(
                  status.stringValue.capitalizeFirstLetter(),
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: const Color(0xFF6B7280)),
                ),
              ),
            ),
          ],
          child: _filterContainer(
            icon: Icons.filter_alt,
            text: statusFilter,
            isHovered: isHovered,
          ),
        ),
      );
    });
  }

  Widget _dateRangeFilter(BuildContext context) {
    return Obx(() {
      final startDate = controller.startDate.value;
      final endDate = controller.endDate.value;
      final text = startDate.isEmpty
          ? AppStrings.dateRange
          : "${controller.formatDisplayDate(startDate)} - "
              "${controller.formatDisplayDate(endDate)}";
      final icon = startDate.isEmpty ? Icons.arrow_drop_down : Icons.close;

      return HoverWidget(
        onTap: () {
          controller.searchFocusNode.unfocus();
          startDate.isNotEmpty
              ? controller.clearDateRange()
              : _openDatePicker(context);
        },
        builder: (isHovered) => _filterContainer(
          icon: Icons.calendar_today,
          text: text,
          trailingIcon: icon,
          isHovered: isHovered,
        ),
      );
    });
  }

  Widget _filterContainer({
    required IconData icon,
    required String text,
    IconData trailingIcon = Icons.arrow_drop_down,
    bool isHovered = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: Helpers.isMobile ? 36 : 40,
      padding: EdgeInsets.symmetric(
        horizontal: Helpers.isMobile ? 8 : 12,
      ),
      transform: isHovered
          ? (Matrix4.identity()..translate(0.0, -2.0, 0.0))
          : Matrix4.identity(),
      decoration: BoxDecoration(
        border: Border.all(
            color: isHovered ? AppColors.primary : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: AppColors.white,
        boxShadow: isHovered
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isHovered ? AppColors.primary : Colors.grey.shade600,
            size: Helpers.isMobile ? 16 : 18,
          ),
          SizedBox(width: Helpers.isMobile ? 4 : 8),
          Flexible(
            child: Text(
              text,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isHovered ? AppColors.primary : const Color(0xFF1F2937),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: Helpers.isMobile ? 2 : 4),
          Icon(
            trailingIcon,
            color: isHovered ? AppColors.primary : Colors.grey.shade400,
            size: Helpers.isMobile ? 18 : 20,
          ),
        ],
      ),
    );
  }

  Future<void> _openDatePicker(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        DateTime? start;
        DateTime? end;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                width: Helpers.isMobile ? Get.width * 0.9 : 400,
                padding: EdgeInsets.all(Helpers.isMobile ? 16 : 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          AppStrings.selectDateRange,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    verticalSpace20,

                    // Start Date
                    InkWell(
                      onTap: () async {
                        final picked = await _pickDate(
                          context,
                          initialDate: start ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            start = picked;
                            if (end != null && end!.isBefore(picked)) {
                              end = null;
                            }
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.grey.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  AppStrings.startDate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  start != null
                                      ? DateFormat('dd MMM yyyy').format(start!)
                                      : AppStrings.selectDate,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: start != null
                                        ? AppColors.black
                                        : AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.calendar_today,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    verticalSpace16,

                    // End Date
                    InkWell(
                      onTap: () async {
                        final picked = await _pickDate(
                          context,
                          initialDate: end ?? DateTime.now(),
                          firstDate: start ?? DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() => end = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.grey.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  AppStrings.endDate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  end != null
                                      ? DateFormat('dd MMM yyyy').format(end!)
                                      : AppStrings.selectDate,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: end != null
                                        ? AppColors.black
                                        : AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.calendar_today,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    verticalSpace20,

                    // Action Buttons
                    Helpers.isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PrimaryButton(
                                onPressed: start != null && end != null
                                    ? () {
                                        Navigator.of(context).pop();
                                        Future.delayed(
                                          const Duration(milliseconds: 100),
                                          () => controller.applyDateRange(
                                              start!, end!),
                                        );
                                      }
                                    : null,
                                text: AppStrings.apply,
                              ),
                              verticalSpace12,
                              OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 24),
                                  side: const BorderSide(
                                      color: AppColors.grey, width: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  AppStrings.cancel,
                                  style: TextStyle(color: AppColors.grey),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  AppStrings.cancel,
                                  style: TextStyle(color: AppColors.grey),
                                ),
                              ),
                              horizontalSpace12,
                              PrimaryButton(
                                onPressed: start != null && end != null
                                    ? () {
                                        Navigator.of(context).pop();
                                        Future.delayed(
                                          const Duration(milliseconds: 100),
                                          () => controller.applyDateRange(
                                              start!, end!),
                                        );
                                      }
                                    : null,
                                text: AppStrings.apply,
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<DateTime?> _pickDate(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    DateTime? selectedDate;

    await showDialog<DateTime>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: Helpers.isMobile ? Get.width * 0.95 : 400,
              maxHeight: Helpers.isMobile ? Get.height * 0.7 : 550,
            ),
            padding: EdgeInsets.all(Helpers.isMobile ? 12 : 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(initialDate),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(dialogContext),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                verticalSpace16,
                // Calendar
                Expanded(
                  child: CalendarDatePicker(
                    initialDate: initialDate,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    onDateChanged: (DateTime date) {
                      selectedDate = date;
                      Navigator.pop(dialogContext);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return selectedDate;
  }
}
