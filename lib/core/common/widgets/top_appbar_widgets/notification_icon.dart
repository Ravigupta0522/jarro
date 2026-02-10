import 'package:vfoods/core/helpers/exports.dart';

class AppBarNotificationIcon extends StatelessWidget {
  const AppBarNotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final RxBool isTtsEnabled = StorageService().isTtsSoundEnabled.obs;

    return PopupMenuButton<int>(
      offset: const Offset(0, 35),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      color: Colors.white,
      tooltip: 'Notifications',
      itemBuilder: (context) => [
        _buildHeaderMenuItem(),
        _buildTtsSoundMenuItem(isTtsEnabled),
      ],
      child: HoverWidget(
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: isHovered
                ? (Matrix4.identity()..scale(1.1))
                : Matrix4.identity(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(
                Icons.notifications_outlined,
                color: AppColors.primary,
              ),
            ),
          );
        },
      ),
    );
  }

  PopupMenuItem<int> _buildHeaderMenuItem() {
    return PopupMenuItem<int>(
      enabled: false,
      height: 60,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Sound Settings',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Control TTS sound notifications',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: Colors.grey.shade200),
        ],
      ),
    );
  }

  PopupMenuItem<int> _buildTtsSoundMenuItem(RxBool isTtsEnabled) {
    return PopupMenuItem<int>(
      enabled: false, // Disable selection to prevent menu from closing
      height: 64,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200),
        child: Obx(() {
          return Row(
            children: [
              const Icon(
                Icons.volume_up_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'TTS Sound',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isTtsEnabled.value
                          ? 'Sound notifications enabled'
                          : 'Sound notifications disabled',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  isTtsEnabled.value = !isTtsEnabled.value;
                  StorageService().setTtsSoundEnabled(isTtsEnabled.value);
                },
                child: Container(
                  width: 44,
                  height: 24,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isTtsEnabled.value
                        ? AppColors.primary.withOpacity(0.2)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isTtsEnabled.value
                          ? AppColors.primary.withOpacity(0.5)
                          : Colors.grey.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    alignment: isTtsEnabled.value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: isTtsEnabled.value
                            ? AppColors.primary
                            : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          isTtsEnabled.value
                              ? Icons.volume_up
                              : Icons.volume_off,
                          size: 10,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
