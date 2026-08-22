import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/config/app_config.dart';

/// Conexão WebSocket com `/ws/boards/{boardId}` para receber eventos de
/// mudança em tempo real de outros colaboradores. Reconecta sozinha com
/// backoff exponencial limitado em caso de queda.
class BoardSocket {
  final String boardId;
  final String? Function() getAccessToken;

  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  Timer? _reconnectTimer;
  int _retryCount = 0;
  bool _closed = false;

  BoardSocket({required this.boardId, required this.getAccessToken});

  Stream<Map<String, dynamic>> connect() {
    _controller = StreamController<Map<String, dynamic>>.broadcast();
    _closed = false;
    _open();
    return _controller!.stream;
  }

  void _open() {
    final token = getAccessToken();
    if (token == null || _closed) return;

    final base = AppConfig.apiBaseUrl.replaceFirst('http', 'ws');
    final uri = Uri.parse('$base/ws/boards/$boardId?token=$token');
    final channel = WebSocketChannel.connect(uri);
    _channel = channel;

    channel.stream.listen(
      (message) {
        _retryCount = 0;
        try {
          final decoded = jsonDecode(message as String) as Map<String, dynamic>;
          _controller?.add(decoded);
        } catch (_) {
          // Mensagem inesperada — ignora, não derruba a conexão.
        }
      },
      onDone: _scheduleReconnect,
      onError: (_) => _scheduleReconnect(),
      cancelOnError: true,
    );
  }

  void _scheduleReconnect() {
    if (_closed) return;
    _retryCount = (_retryCount + 1).clamp(1, 6);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: 1 << _retryCount), _open);
  }

  void dispose() {
    _closed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _controller?.close();
  }
}
