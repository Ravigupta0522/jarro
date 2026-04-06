import 'package:vfoods/core/helpers/exports.dart';

class SyncIconWidget extends GetWidget<SyncController> {
  const SyncIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      IconData icon;
      Color color;
      String tooltip;

      switch (controller.status) {
        case SyncStatus.synced:
          icon = Icons.cloud_done_rounded;
          color = Colors.green;
          tooltip = 'Synced';
          break;
        case SyncStatus.partiallySynced:
          icon = Icons.cloud_queue_rounded;
          color = Colors.orange;
          tooltip = 'Partially Synced';
          break;
        case SyncStatus.syncing:
          return _buildSyncingIcon();
        case SyncStatus.offline:
          icon = Icons.cloud_off_rounded;
          color = Colors.red;
          tooltip = 'Offline';
          break;
      }

      return Tooltip(
        message: tooltip,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(icon, color: color, size: 20),
        ),
      );
    });
  }

  Widget _buildSyncingIcon() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      ),
    );
  }
}
