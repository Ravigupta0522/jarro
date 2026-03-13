import 'package:vfoods/core/helpers/exports.dart';
import '../../controller/admin_profile_controller.dart';
import '../../widgets/settings_card.dart';

class OperatingHoursWidget extends GetView<AdminProfileController> {
  const OperatingHoursWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(child: _buildBody()),
          ],
        );
      }),
    );
  }

  Widget _buildBody() {
    final isDesktop = Helpers.isDesktop;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 40 : 16),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 1000 : double.infinity,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              verticalSpace30,
              _buildOperatingHoursCard(),
              verticalSpace30,
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.8),
                  ],
                ),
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
                Icons.schedule_rounded,
                color: AppColors.white,
                size: 28,
              ),
            ),
            horizontalSpace16,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.operatingHours.tr,
                    style: f24BoldBlack,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.manageWeeklySchedule.tr,
                    style: f14RegularGrey,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOperatingHoursCard() {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _build24x7Toggle(),
          verticalSpace24,
          Obx(() {
            if (controller.is24x7.value) {
              return _build24x7Message();
            }
            return _buildWeekSchedule();
          }),
        ],
      ),
    );
  }

  Widget _build24x7Toggle() {
    return Obx(() {
      final is24x7 = controller.is24x7.value;

      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => controller.toggle24x7(!is24x7),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: is24x7
                  ? LinearGradient(
                      colors: [
                        AppColors.green.withOpacity(0.1),
                        AppColors.successGreen.withOpacity(0.05),
                      ],
                    )
                  : null,
              color: is24x7 ? null : AppColors.grey100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: is24x7
                    ? AppColors.green.withOpacity(0.3)
                    : AppColors.grey300,
                width: 1.5,
              ),
              boxShadow: is24x7
                  ? [
                      BoxShadow(
                        color: AppColors.green.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: is24x7
                        ? const LinearGradient(
                            colors: [AppColors.green, AppColors.successGreen],
                          )
                        : null,
                    color: is24x7 ? null : AppColors.grey400,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: is24x7
                        ? [
                            BoxShadow(
                              color: AppColors.green.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    Icons.all_inclusive_rounded,
                    color: is24x7 ? AppColors.white : AppColors.grey600,
                    size: 28,
                  ),
                ),
                horizontalSpace16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.operation24x7.tr,
                        style: f18BoldBlack.copyWith(
                          color: is24x7 ? AppColors.green : AppColors.grey800,
                        ),
                      ),
                      verticalSpace4,
                      Text(
                        is24x7
                            ? AppStrings.alwaysOpenMessage.tr
                            : AppStrings.enable24x7Mode.tr,
                        style: f14RegularGrey.copyWith(
                          color: AppColors.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: is24x7,
                  onChanged: controller.toggle24x7,
                  activeColor: AppColors.green,
                  activeTrackColor: AppColors.green.withOpacity(0.3),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _build24x7Message() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.green.withOpacity(0.08),
            AppColors.successGreen.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.green.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.green.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.white,
              size: 32,
            ),
          ),
          horizontalSpace20,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.alwaysOpen.tr,
                  style: f18BoldBlack,
                ),
                verticalSpace8,
                Text(
                  AppStrings.alwaysOpenDescription.tr,
                  style: f14RegularGrey.copyWith(
                    color: AppColors.grey600,
                    height: 1.5,
                  ),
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
                    Icons.calendar_month_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                horizontalSpace12,
                Text(
                  AppStrings.weeklySchedule.tr,
                  style: f18BoldBlack,
                ),
              ],
            ),
            verticalSpace20,
            ...List.generate(
              controller.weekSchedule.length,
              (index) => _buildDayScheduleRow(index),
            ),
          ],
        ));
  }

  Widget _buildDayScheduleRow(int index) {
    final isLast = index == controller.weekSchedule.length - 1;

    return Obx(() {
      final schedule = controller.weekSchedule[index];
      final isOpen = schedule.isOpen ?? false;

      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isOpen
                  ? LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.08),
                        AppColors.primary.withOpacity(0.04),
                      ],
                    )
                  : null,
              color: isOpen ? null : AppColors.grey100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isOpen
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.grey200,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: isOpen
                            ? LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withOpacity(0.8),
                                ],
                              )
                            : null,
                        color: isOpen ? null : AppColors.grey300,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          (schedule.day ?? '').substring(0, 3).toUpperCase(),
                          style: f14BoldBlack.copyWith(
                            color: isOpen ? AppColors.white : AppColors.grey600,
                          ),
                        ),
                      ),
                    ),
                    horizontalSpace16,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            schedule.day ?? '',
                            style: f16BoldBlack.copyWith(
                              color: isOpen
                                  ? AppColors.primary
                                  : AppColors.grey600,
                            ),
                          ),
                          verticalSpace4,
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color:
                                      isOpen ? AppColors.green : AppColors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              horizontalSpace8,
                              Text(
                                isOpen
                                    ? AppStrings.open.tr
                                    : AppStrings.closed.tr,
                                style: f14SemiboldGrey.copyWith(
                                  color:
                                      isOpen ? AppColors.green : AppColors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isOpen,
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
                      activeTrackColor: AppColors.primary.withOpacity(0.3),
                    ),
                  ],
                ),
                if (isOpen) ...[
                  verticalSpace20,
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.grey200,
                        width: 1,
                      ),
                    ),
                    child: Helpers.isDesktop
                        ? Row(
                            children: [
                              Expanded(
                                child: _buildTimePicker(
                                  label: AppStrings.openingTime.tr,
                                  time: schedule.openTime ?? '09:00',
                                  icon: Icons.wb_sunny_rounded,
                                  onChanged: (time) {
                                    controller.updateDaySchedule(
                                      index,
                                      schedule.copyWith(openTime: time),
                                    );
                                  },
                                ),
                              ),
                              horizontalSpace20,
                              Container(
                                width: 1,
                                height: 60,
                                color: AppColors.grey200,
                              ),
                              horizontalSpace20,
                              Expanded(
                                child: _buildTimePicker(
                                  label: AppStrings.closingTime.tr,
                                  time: schedule.closeTime ?? '22:00',
                                  icon: Icons.nightlight_round,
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
                        : Column(
                            children: [
                              _buildTimePicker(
                                label: AppStrings.openingTime.tr,
                                time: schedule.openTime ?? '09:00',
                                icon: Icons.wb_sunny_rounded,
                                onChanged: (time) {
                                  controller.updateDaySchedule(
                                    index,
                                    schedule.copyWith(openTime: time),
                                  );
                                },
                              ),
                              verticalSpace16,
                              Container(
                                height: 1,
                                color: AppColors.grey200,
                              ),
                              verticalSpace16,
                              _buildTimePicker(
                                label: AppStrings.closingTime.tr,
                                time: schedule.closeTime ?? '22:00',
                                icon: Icons.nightlight_round,
                                onChanged: (time) {
                                  controller.updateDaySchedule(
                                    index,
                                    schedule.copyWith(closeTime: time),
                                  );
                                },
                              ),
                            ],
                          ),
                  ),
                ],
              ],
            ),
          ),
          if (!isLast) verticalSpace16,
        ],
      );
    });
  }

  Widget _buildTimePicker({
    required String label,
    required String time,
    required IconData icon,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: AppColors.primary,
            ),
            horizontalSpace8,
            Text(
              label,
              style: f12SemiboldGrey.copyWith(
                color: AppColors.grey600,
              ),
            ),
          ],
        ),
        verticalSpace12,
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () async {
              final TimeOfDay? picked = await showTimePicker(
                context: Get.context!,
                initialTime: Helpers.parseTime(time),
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
                onChanged(Helpers.formatTime(picked));
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.grey300,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  horizontalSpace12,
                  Text(
                    time,
                    style: f16BoldBlack.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: PrimaryButton(
          width: Helpers.isDesktop ? 400 : double.infinity,
          text: AppStrings.saveOperatingHours.tr,
          onPressed: () async {
            await controller.updateRestaurantWorkingHours();
          },
        ),
      ),
    );
  }
}
