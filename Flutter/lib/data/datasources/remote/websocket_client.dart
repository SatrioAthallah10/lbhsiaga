import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketClient {
  WebSocketChannel? _channel;
  final String _url;
  final _eventController = StreamController<dynamic>.broadcast();

  WebSocketClient(this._url);

  Stream<dynamic> get events => _eventController.stream;

  void connect(String token) {
    if (_channel != null) return;

    // Convert http/https to ws/wss
    final wsUrl = _url.replaceFirst('http', 'ws');

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('$wsUrl/delivery/ws?token=$token'),
      );

      _channel!.stream.listen(
        (data) {
          _eventController.add(data);
        },
        onError: (error) {
          debugPrint('WebSocket Error: $error');
          disconnect();
        },
        onDone: () {
          debugPrint('WebSocket connection closed');
          disconnect();
        },
      );
    } catch (e) {
      debugPrint('WebSocket connection failed: $e');
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}
