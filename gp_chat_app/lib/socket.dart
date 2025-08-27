import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService extends ChangeNotifier {
  late IO.Socket _socket;
  bool _isConnected = false;
  String? _lastError;

  bool get isConnected => _isConnected;
  String? get lastError => _lastError;

  void initSocket() {
    _socket = IO.io('http://192.168.207.4:5000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    _socket.connect();

    _socket.onConnectError((data) {
      _lastError =
          'Failed to connect to the socket server: ${data is String ? data : data.toString()}';
      debugPrint('Socket Connect Error: $_lastError');
      notifyListeners();
    });

    _socket.onConnect((_) {
      _isConnected = true;
      notifyListeners();
    });

    _socket.onDisconnect((_) {
      _isConnected = false;
      notifyListeners();
    });

    _socket.on("error", (data) {
      _lastError = data is String ? data : data.toString();
      debugPrint('Socket Error: $_lastError');

      notifyListeners();
    });
  }

  void on(String event, Function(dynamic) handler) {
    _socket.on(event, handler);
  }

  void off(String event) {
    _socket.off(event);
  }

  void emit(String event, dynamic data) {
    _socket.emit(event, data);
  }

  void setLastError(String error) {
    _lastError = error;
    notifyListeners();
  }
}
