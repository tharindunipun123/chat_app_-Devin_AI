import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:chat_app/config/app_config.dart';

class SocketService {
  io.Socket? _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  io.Socket? get socket => _socket;

  void connect(String token) {
    _socket = io.io(
      AppConfig.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );

    _socket!.onConnect((_) {
      _isConnected = true;
      debugPrint('Socket connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      debugPrint('Socket disconnected');
    });

    _socket!.onConnectError((error) {
      _isConnected = false;
      debugPrint('Socket connection error: $error');
    });
  }

  void sendMessage(String receiverId, String message, {String type = 'text'}) {
    _socket?.emit('send_message', {
      'receiverId': receiverId,
      'message': message,
      'type': type,
    });
  }

  void sendTyping(String receiverId) {
    _socket?.emit('typing', {'receiverId': receiverId});
  }

  void sendStopTyping(String receiverId) {
    _socket?.emit('stop_typing', {'receiverId': receiverId});
  }

  void markMessageSeen(String senderId) {
    _socket?.emit('message_seen', {'senderId': senderId});
  }

  void markMessageDelivered(String messageId) {
    _socket?.emit('message_delivered', {'messageId': messageId});
  }

  void onReceiveMessage(Function(dynamic) callback) {
    _socket?.on('receive_message', callback);
  }

  void onMessageSent(Function(dynamic) callback) {
    _socket?.on('message_sent', callback);
  }

  void onUserTyping(Function(dynamic) callback) {
    _socket?.on('user_typing', callback);
  }

  void onUserOnline(Function(dynamic) callback) {
    _socket?.on('user_online', callback);
  }

  void onUserOffline(Function(dynamic) callback) {
    _socket?.on('user_offline', callback);
  }

  void onOnlineUsers(Function(dynamic) callback) {
    _socket?.on('online_users', callback);
  }

  void onMessagesSeen(Function(dynamic) callback) {
    _socket?.on('messages_seen', callback);
  }

  void onDeliveryStatus(Function(dynamic) callback) {
    _socket?.on('delivery_status', callback);
  }

  void onMessageError(Function(dynamic) callback) {
    _socket?.on('message_error', callback);
  }

  void removeAllListeners() {
    _socket?.clearListeners();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
  }
}
