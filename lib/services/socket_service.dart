import 'dart:developer';

import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService extends GetxService {
  static SocketService get instance => Get.find<SocketService>();
  late IO.Socket socket;
  RxBool isConnected = false.obs;
  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  Future<void> initialize() async {
    final url =
        '${AppConstants.baseUrl}/?token=${StorageService().accessToken}';
    socket = IO.io(
      url,
      IO.OptionBuilder()
          .setTransports(['websocket']) // <-- important!
          .enableReconnection()
          .build(),
    );
    log('socket url: $url');
    socket.onConnectError((data) {
      isConnected.value = false;
      log('connect error: $data');
    });
    socket.onConnect((v) {
      isConnected.value = true;
      log('connected to socket $v');
    });
    socket.onDisconnect((_) {
      isConnected.value = false;
      log('disconnected from socket');
    });
    socket.onAny((e, d) {
      log('event: $e, data: $d');
    });
  }

  void connect() async {
    socket.connect();
  }

  void disconnect() {
    socket.disconnect();
  }

  void emit(String event, dynamic data) {
    socket.emit(event, data);
  }

  void on(String event, Function(dynamic) callback) {
    socket.on(event, callback);
  }

  void off(String event) {
    socket.off(event);
  }
}
