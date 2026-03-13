import 'dart:async';
import 'package:vfoods/core/helpers/exports.dart';

class OrderTimerCard extends StatefulWidget {
  final DateTime orderTime;
  final int totalDurationMinutes;
  final OrderStatus? status;

  const OrderTimerCard({
    super.key,
    required this.orderTime,
    required this.totalDurationMinutes,
    this.status,
  });

  @override
  State<OrderTimerCard> createState() => _OrderTimerCardState();
}

class _OrderTimerCardState extends State<OrderTimerCard> {
  late Timer _timer;
  Duration _remaining = Duration.zero;
  bool _isNearEnd = false;

  // To avoid jumping values, we initialize in initState

  @override
  void initState() {
    super.initState();
    _calculateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _calculateTime();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _calculateTime() {
    if (widget.status == OrderStatus.pending) {
      // If order is pending, we don't calculate time or show countdown
      return;
    }

    final now = DateTime.now();
    final target =
        widget.orderTime.add(Duration(minutes: widget.totalDurationMinutes));

    // If target is in past (which shouldn't happen for new orders usually), we handle gracefully
    if (now.isAfter(target)) {
      setState(() {
        _remaining = const Duration(minutes: 5);
        _isNearEnd = true;
      });
      return;
    }

    final diff = target.difference(now);

    if (diff.inMinutes <= 5) {
      // User request: "last 5 min par jake rok do" (stop at last 5 mins)
      setState(() {
        _remaining = const Duration(minutes: 5);
        _isNearEnd = true;
      });
    } else {
      setState(() {
        _remaining = diff;
        _isNearEnd = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If pending, show pending UI
    if (widget.status == OrderStatus.pending) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time_filled,
                            size: 14, color: AppColors.orange),
                        horizontalSpace5,
                        Text(
                          AppStrings.waiting.tr,
                          style: const TextStyle(
                            color: AppColors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  verticalSpace10,
                  // Title
                  Text(
                    AppStrings.waitingforconfirmation.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  verticalSpace5,
                  // Subtitle
                  Text(
                    AppStrings.restaurantConfirmOrderSoon.tr,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpace16,
            // Timer Box (Static for Pending)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.orange.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.hourglass_empty_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  Text(
                    AppStrings.soon.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 14, color: AppColors.green),
                      horizontalSpace5,
                      Text(
                        _isNearEnd
                            ? AppStrings.almostReady.tr
                            : AppStrings.onTime.tr,
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                verticalSpace10,
                // Title
                Text(
                  _isNearEnd
                      ? AppStrings.almostReadyForDelivery.tr
                      : AppStrings.preparingYourFood.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                verticalSpace5,
                // Subtitle
                Text(
                  _isNearEnd
                      ? AppStrings.justaFewMoreMoments.tr
                      : AppStrings.chefsWorkingMagicOrder.tr,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.grey,
                    height: 1.4,
                  ),
                ),
                if (!_isNearEnd) ...[
                  verticalSpace10,
                  GestureDetector(
                    child: Row(
                      children: [
                        Text(
                          AppStrings.viewGuidelines.tr,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        horizontalSpace5,
                        const Icon(Icons.arrow_forward_ios,
                            size: 10, color: AppColors.black),
                      ],
                    ),
                  ),
                ]
              ],
            ),
          ),
          horizontalSpace16,
          // Timer Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.green.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${_remaining.inMinutes}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
                Text(
                  AppStrings.mins.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
