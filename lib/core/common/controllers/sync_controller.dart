import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:vfoods/core/helpers/exports.dart';

enum SyncStatus { synced, partiallySynced, offline, syncing }

class SyncController extends GetxController {
  final _status = SyncStatus.synced.obs;
  SyncStatus get status => _status.value;

  final _isOnline = true.obs;
  bool get isOnline => _isOnline.value;

  @override
  void onInit() {
    super.onInit();
    _checkInitialConnectivity();
    Connectivity().onConnectivityChanged.listen(_updateConnectivity);
  }

  Future<void> _checkInitialConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    _updateConnectivity(result);
  }

  void _updateConnectivity(dynamic result) {
    // result is List<ConnectivityResult> in newer version or ConnectivityResult in older.
    // Connectivity ^6.0.0 returns List<ConnectivityResult>.
    bool connected = false;
    if (result is List<ConnectivityResult>) {
       connected = result.any((r) => r != ConnectivityResult.none);
    } else if (result is ConnectivityResult) {
       connected = result != ConnectivityResult.none;
    }
    
    _isOnline.value = connected;
    if (!connected) {
       _status.value = SyncStatus.offline;
    }
  }

  void setStatus(SyncStatus newStatus) {
    _status.value = newStatus;
  }
}
