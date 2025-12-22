import 'package:vfoods/core/helpers/exports.dart';
import '../../controller/admin_profile_controller.dart';

class OperatingHoursWidget extends GetView<AdminProfileController> {
  const OperatingHoursWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final scrollController = ScrollController();

    return SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: Helpers.isDesktop ? 40 : 16,
        vertical: 20,
      ),
      child: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: Helpers.isDesktop ? 900 : double.infinity,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOperatingHoursCard(),
              verticalSpace30,
              _buildSaveButton(scrollController),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOperatingHoursCard() {
    return Card(
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(Helpers.isDesktop ? 24 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                horizontalSpace12,
                const Expanded(
                  child: Text(
                    'Operating Hours',
                    style: f18BoldBlack,
                  ),
                ),
              ],
            ),
            verticalSpace20,
            _build24x7Toggle(),
            verticalSpace20,
            Obx(() {
              if (controller.is24x7.value) {
                return _build24x7Message();
              }
              return _buildWeekSchedule();
            }),
          ],
        ),
      ),
    );
  }

  Widget _build24x7Toggle() {
    return Obx(() => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: controller.is24x7.value
                ? AppColors.green.withOpacity(0.1)
                : AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: controller.is24x7.value
                  ? AppColors.green.withOpacity(0.3)
                  : AppColors.grey300,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.all_inclusive_rounded,
                color: controller.is24x7.value
                    ? AppColors.green
                    : AppColors.grey600,
                size: 28,
              ),
              horizontalSpace12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '24/7 Operation',
                      style: f16BoldBlack.copyWith(
                        color: controller.is24x7.value
                            ? AppColors.green
                            : AppColors.grey800,
                      ),
                    ),
                    verticalSpace4,
                    Text(
                      'Restaurant is open 24 hours a day, 7 days a week',
                      style: f12RegularGrey.copyWith(
                        color: controller.is24x7.value
                            ? AppColors.grey.withOpacity(0.6)
                            : AppColors.grey.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: controller.is24x7.value,
                onChanged: controller.toggle24x7,
                activeColor: AppColors.green,
              ),
            ],
          ),
        ));
  }

  Widget _build24x7Message() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.green.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.green,
            size: 32,
          ),
          horizontalSpace16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Always Open',
                  style: f16BoldBlack,
                ),
                verticalSpace4,
                Text(
                  'Your restaurant is set to operate 24/7. Custom schedules are disabled.',
                  style: f14RegularGrey.copyWith(color: AppColors.grey600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSchedule() {
    return Obx(() => Column(
          children: List.generate(
            controller.weekSchedule.length,
            (index) => _buildDayScheduleRow(index),
          ),
        ));
  }

  Widget _buildDayScheduleRow(int index) {
    final isLast = index == controller.weekSchedule.length - 1;

    // CRITICAL: Wrap in Obx so UI updates when weekSchedule[index] changes
    return Obx(() {
      final schedule = controller.weekSchedule[index];

      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: schedule.isOpen ?? false
                  ? AppColors.primary.withOpacity(0.05)
                  : AppColors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: schedule.isOpen ?? false
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.grey200,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: Helpers.isDesktop ? 120 : 90,
                      child: Text(
                        schedule.day ?? '',
                        style: f16BoldBlack.copyWith(
                          color: (schedule.isOpen ?? false)
                              ? AppColors.primary
                              : AppColors.grey600,
                        ),
                      ),
                    ),
                    if (Helpers.isDesktop) horizontalSpace20,
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            (schedule.isOpen ?? false) ? 'Open' : 'Closed',
                            style: f14SemiboldGrey.copyWith(
                              color: (schedule.isOpen ?? false)
                                  ? AppColors.green
                                  : AppColors.red,
                            ),
                          ),
                          const Spacer(),
                          Switch(
                            value: schedule.isOpen ?? false,
                            onChanged: (value) {
                              controller.updateDaySchedule(
                                index,
                                schedule.copyWith(
                                  isOpen: value,
                                  openTime: value ? '09:00' : null,
                                  closeTime: value ? '22:00' : null,
                                ),
                              );
                            },
                            activeColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (schedule.isOpen ?? false) ...[
                  verticalSpace12,
                  if (Helpers.isDesktop)
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimePicker(
                            label: 'Opening Time',
                            time: schedule.openTime ?? '09:00',
                            onChanged: (time) {
                              controller.updateDaySchedule(
                                index,
                                schedule.copyWith(openTime: time),
                              );
                            },
                          ),
                        ),
                        horizontalSpace16,
                        Expanded(
                          child: _buildTimePicker(
                            label: 'Closing Time',
                            time: schedule.closeTime ?? '22:00',
                            onChanged: (time) {
                              controller.updateDaySchedule(
                                index,
                                schedule.copyWith(closeTime: time),
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildTimePicker(
                          label: 'Opening Time',
                          time: schedule.openTime ?? '09:00',
                          onChanged: (time) {
                            controller.updateDaySchedule(
                              index,
                              schedule.copyWith(openTime: time),
                            );
                          },
                        ),
                        verticalSpace12,
                        _buildTimePicker(
                          label: 'Closing Time',
                          time: schedule.closeTime ?? '22:00',
                          onChanged: (time) {
                            controller.updateDaySchedule(
                              index,
                              schedule.copyWith(closeTime: time),
                            );
                          },
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
          if (!isLast) verticalSpace12,
        ],
      );
    });
  }

  Widget _buildTimePicker({
    required String label,
    required String time,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: f12SemiboldGrey.copyWith(color: AppColors.grey600),
        ),
        verticalSpace8,
        InkWell(
          onTap: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: Get.context!,
              initialTime: _parseTime(time),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.light().copyWith(
                    primaryColor: AppColors.primary,
                    colorScheme: const ColorScheme.light(
                      primary: AppColors.primary,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              onChanged(_formatTime(picked));
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.grey300),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                horizontalSpace12,
                Text(
                  time,
                  style: f14BoldBlack,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildSaveButton(ScrollController scrollController) {
    return Center(
      child: PrimaryButton(
        width: Helpers.isDesktop ? 400 : double.infinity,
        text: 'Save Settings',
        onPressed: () async {
          debugPrint('Save Settings button clicked');
          await controller.updateRestaurantWorkingHours();

          // Scroll to top after save
          if (scrollController.hasClients) {
            scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          }
        },
      ),
    );
  }
}
