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

    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive breakpoints
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;
    final isDesktop = screenWidth >= 900;

    // Responsive spacing
    final horizontalPadding = isMobile ? 10.0 : (isTablet ? 16.0 : 20.0);
    final itemSpacing = isMobile ? 6.0 : (isTablet ? 8.0 : 10.0);
    final verticalSpacing = isMobile ? 8.0 : 10.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: _buildResponsiveLayout(
        context,
        isMobile: isMobile,
        isTablet: isTablet,
        isDesktop: isDesktop,
        itemSpacing: itemSpacing,
        verticalSpacing: verticalSpacing,
      ),
    );
  }

  Widget _buildResponsiveLayout(
    BuildContext context, {
    required bool isMobile,
    required bool isTablet,
    required bool isDesktop,
    required double itemSpacing,
    required double verticalSpacing,
  }) {
    if (isMobile) {
      // Mobile: Stacked layout - search bar on top, 3 buttons below
      return Column(
        children: [
          // Search bar - full width
          SizedBox(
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
          SizedBox(height: verticalSpacing),
          // Filter buttons - equal width grid
          Row(
            children: [
              Expanded(child: _statusFilter()),
              SizedBox(width: itemSpacing),
              Expanded(child: _dateRangeFilter(context)),
              SizedBox(width: itemSpacing),
              Expanded(child: _downloadButton()),
            ],
          ),
        ],
      );
    } else if (isTablet) {
      // Tablet: 2 rows - search + status on top, date + download below
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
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
              ),
              SizedBox(width: itemSpacing),
              Expanded(child: _statusFilter()),
            ],
          ),
          SizedBox(height: verticalSpacing),
          Row(
            children: [
              Expanded(child: _dateRangeFilter(context)),
              SizedBox(width: itemSpacing),
              Expanded(child: _downloadButton()),
            ],
          ),
        ],
      );
    } else {
      // Desktop: Single row - all elements horizontal
      return Row(
        children: [
          Expanded(
            flex: 3,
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
          ),
          SizedBox(width: itemSpacing),
          _statusFilter(),
          SizedBox(width: itemSpacing),
          _dateRangeFilter(context),
          SizedBox(width: itemSpacing),
          _downloadButton(),
        ],
      );
    }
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
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.all,
                      style: f14RegularGrey.copyWith(
                        color: statusFilter == AppStrings.all
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: statusFilter == AppStrings.all
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (statusFilter == AppStrings.all)
                    const Icon(
                      Icons.check,
                      color: AppColors.primary,
                      size: 18,
                    ),
                ],
              ),
            ),
            ...OrderStatus.values.map(
              (status) {
                final statusValue = status.stringValue.capitalizeFirstLetter();
                final isSelected = statusFilter.toLowerCase() ==
                    status.stringValue.toLowerCase();
                return PopupMenuItem(
                  value: status.stringValue,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          statusValue,
                          style: f14RegularGrey.copyWith(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check,
                          color: AppColors.primary,
                          size: 18,
                        ),
                    ],
                  ),
                );
              },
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

  Widget _downloadButton() {
    return HoverWidget(
      onTap: () {
        controller.searchFocusNode.unfocus();
        _showDownloadDialog(context);
      },
      builder: (isHovered) => _filterContainer(
        icon: Icons.download,
        text: AppStrings.downloadExcel,
        isHovered: isHovered,
      ),
    );
  }

  Widget _filterContainer({
    required IconData icon,
    required String text,
    IconData trailingIcon = Icons.arrow_drop_down,
    bool isHovered = false,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;

    // Responsive sizing
    final horizontalPadding = isMobile ? 6.0 : (isTablet ? 10.0 : 12.0);
    final mainIconSize = isMobile ? 14.0 : (isTablet ? 16.0 : 18.0);
    final trailingIconSize = isMobile ? 16.0 : (isTablet ? 18.0 : 20.0);
    final iconTextSpacing = isMobile ? 3.0 : (isTablet ? 6.0 : 8.0);
    final textTrailingSpacing = isMobile ? 2.0 : (isTablet ? 3.0 : 4.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      transform: isHovered
          ? (Matrix4.identity()..translate(0.0, -2.0, 0.0))
          : Matrix4.identity(),
      decoration: BoxDecoration(
        border:
            Border.all(color: isHovered ? AppColors.primary : AppColors.border),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isHovered ? AppColors.primary : AppColors.textSecondary,
            size: mainIconSize,
          ),
          SizedBox(width: iconTextSpacing),
          Flexible(
            child: Text(
              text,
              style: (isMobile ? f12RegularGrey : f14SemiboldBlack).copyWith(
                color: isHovered ? AppColors.primary : AppColors.textPrimary,
                fontWeight: isMobile ? FontWeight.w500 : FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          SizedBox(width: textTrailingSpacing),
          Icon(
            trailingIcon,
            color: isHovered ? AppColors.primary : AppColors.textSecondary,
            size: trailingIconSize,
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
                          style: f18BoldBlack,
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
                                  style: f12RegularGrey,
                                ),
                                verticalSpace4,
                                Text(
                                  start != null
                                      ? DateFormat('dd MMM yyyy').format(start!)
                                      : AppStrings.selectDate,
                                  style: f14SemiboldBlack.copyWith(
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
                                  style: f12RegularGrey,
                                ),
                                verticalSpace4,
                                Text(
                                  end != null
                                      ? DateFormat('dd MMM yyyy').format(end!)
                                      : AppStrings.selectDate,
                                  style: f14SemiboldBlack.copyWith(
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
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  AppStrings.cancel,
                                  style: f14RegularGrey,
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
                                  style: f14RegularGrey,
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
                      style: f18BoldBlack,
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

  Future<void> _showDownloadDialog(BuildContext context) async {
    DateTime? startDate;
    DateTime? endDate;
    String selectedStatus = AppStrings.all;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                width: Helpers.isMobile ? Get.width * 0.9 : 450,
                padding: EdgeInsets.all(Helpers.isMobile ? 16 : 24),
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
                        Row(
                          children: [
                            const Icon(
                              Icons.download,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            horizontalSpace12,
                            const Text(
                              'Download Orders',
                              style: f18BoldBlack,
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    verticalSpace8,
                    Text(
                      'Select filters to download orders in Excel format',
                      style: f14RegularGrey.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    verticalSpace20,

                    // Status Filter
                    const Text(
                      'Order Status',
                      style: f14SemiboldBlack,
                    ),
                    verticalSpace8,
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedStatus,
                          isExpanded: true,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          items: [
                            DropdownMenuItem(
                              value: AppStrings.all,
                              child: Text(
                                AppStrings.all,
                                style: f14RegularGrey.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            ...OrderStatus.values.map(
                              (status) => DropdownMenuItem(
                                value: status.stringValue,
                                child: Text(
                                  status.stringValue.capitalizeFirstLetter(),
                                  style: f14RegularGrey.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => selectedStatus = value);
                            }
                          },
                        ),
                      ),
                    ),
                    verticalSpace20,

                    // Date Range
                    const Text(
                      'Date Range (Optional)',
                      style: f14SemiboldBlack,
                    ),
                    verticalSpace8,

                    // Start Date
                    InkWell(
                      onTap: () async {
                        final picked = await _pickDate(
                          context,
                          initialDate: startDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            startDate = picked;
                            if (endDate != null && endDate!.isBefore(picked)) {
                              endDate = null;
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
                                  style: f12RegularGrey,
                                ),
                                verticalSpace4,
                                Text(
                                  startDate != null
                                      ? DateFormat('dd MMM yyyy')
                                          .format(startDate!)
                                      : AppStrings.selectDate,
                                  style: f14SemiboldBlack.copyWith(
                                    color: startDate != null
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
                    verticalSpace12,

                    // End Date
                    InkWell(
                      onTap: () async {
                        final picked = await _pickDate(
                          context,
                          initialDate: endDate ?? DateTime.now(),
                          firstDate: startDate ?? DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() => endDate = picked);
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
                                  style: f12RegularGrey,
                                ),
                                verticalSpace4,
                                Text(
                                  endDate != null
                                      ? DateFormat('dd MMM yyyy')
                                          .format(endDate!)
                                      : AppStrings.selectDate,
                                  style: f14SemiboldBlack.copyWith(
                                    color: endDate != null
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
                    verticalSpace24,

                    // Action Buttons
                    Helpers.isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PrimaryButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _downloadWithFilters(
                                    selectedStatus,
                                    startDate,
                                    endDate,
                                  );
                                },
                                text: 'Download Excel',
                                rightIcon: Icons.download,
                              ),
                              verticalSpace12,
                              OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 24),
                                  side: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  AppStrings.cancel,
                                  style: f14RegularGrey,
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
                                  style: f14RegularGrey,
                                ),
                              ),
                              horizontalSpace12,
                              PrimaryButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _downloadWithFilters(
                                    selectedStatus,
                                    startDate,
                                    endDate,
                                  );
                                },
                                text: 'Download Excel',
                                rightIcon: Icons.download,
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

  void _downloadWithFilters(
    String status,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    // Apply filters temporarily for download
    final originalStatus = controller.selectedStatusFilter.value;
    final originalStartDate = controller.startDate.value;
    final originalEndDate = controller.endDate.value;

    // Set download filters
    if (status != AppStrings.all) {
      controller.selectedStatusFilter.value = status;
    }
    if (startDate != null && endDate != null) {
      controller.startDate.value = DateFormat('yyyy-MM-dd').format(startDate);
      controller.endDate.value = DateFormat('yyyy-MM-dd').format(endDate);
    }

    // Download
    controller.exportOrdersToExcel();

    // Restore original filters after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      controller.selectedStatusFilter.value = originalStatus;
      controller.startDate.value = originalStartDate;
      controller.endDate.value = originalEndDate;
    });
  }
}
