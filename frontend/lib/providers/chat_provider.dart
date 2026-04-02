import 'package:flutter/material.dart';
import 'package:chat_app/models/message_model.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/models/conversation_model.dart';
import 'package:chat_app/services/api_service.dart';
import 'package:chat_app/services/socket_service.dart';

class ChatProvider with ChangeNotifier {
  final ApiService _apiService;
  final SocketService _socketService;

  List<UserModel> _users = [];
  List<MessageModel> _messages = [];
  List<ConversationModel> _conversations = [];
  Set<String> _onlineUserIds = {};
  final Map<String, bool> _typingUsers = {};
  bool _isLoading = false;

  ChatProvider(this._apiService, this._socketService);

  List<UserModel> get users => _users;
  List<MessageModel> get messages => _messages;
  List<ConversationModel> get conversations => _conversations;
  Set<String> get onlineUserIds => _onlineUserIds;
  Map<String, bool> get typingUsers => _typingUsers;
  bool get isLoading => _isLoading;

  bool isUserOnline(String userId) => _onlineUserIds.contains(userId);
  bool isUserTyping(String userId) => _typingUsers[userId] ?? false;

  void initSocketListeners(String currentUserId) {
    _socketService.onReceiveMessage((data) {
      final msg = MessageModel.fromJson(data as Map<String, dynamic>);
      _messages.add(msg);
      _socketService.markMessageDelivered(msg.id);
      _updateConversationWithMessage(msg);
      notifyListeners();
    });

    _socketService.onMessageSent((data) {
      final msg = MessageModel.fromJson(data as Map<String, dynamic>);
      _messages.add(msg);
      _updateConversationWithMessage(msg);
      notifyListeners();
    });

    _socketService.onUserTyping((data) {
      final userId = data['userId'] as String;
      final isTyping = data['isTyping'] as bool;
      _typingUsers[userId] = isTyping;
      notifyListeners();
    });

    _socketService.onUserOnline((data) {
      final userId = data['userId'] as String;
      _onlineUserIds.add(userId);
      _updateUserOnlineStatus(userId, true);
      notifyListeners();
    });

    _socketService.onUserOffline((data) {
      final userId = data['userId'] as String;
      _onlineUserIds.remove(userId);
      _updateUserOnlineStatus(userId, false);
      notifyListeners();
    });

    _socketService.onOnlineUsers((data) {
      final userIds = (data as List).map((e) => e.toString()).toSet();
      _onlineUserIds = userIds;
      notifyListeners();
    });

    _socketService.onMessagesSeen((data) {
      notifyListeners();
    });

    _socketService.onDeliveryStatus((data) {
      notifyListeners();
    });
  }

  void _updateUserOnlineStatus(String userId, bool isOnline) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(onlineStatus: isOnline);
    }
  }

  void _updateConversationWithMessage(MessageModel msg) {
    // Refresh conversations when a new message arrives
    loadConversations();
  }

  Future<void> loadUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.getUsers();
      _users = data
          .map((json) => UserModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading users: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMessages(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.getMessages(userId);
      _messages = data
          .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading messages: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadConversations() async {
    try {
      final data = await _apiService.getConversations();
      _conversations = data
          .map((json) =>
              ConversationModel.fromJson(json as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading conversations: $e');
    }
  }

  void sendMessage(String receiverId, String message, {String type = 'text'}) {
    _socketService.sendMessage(receiverId, message, type: type);
  }

  void sendTyping(String receiverId) {
    _socketService.sendTyping(receiverId);
  }

  void sendStopTyping(String receiverId) {
    _socketService.sendStopTyping(receiverId);
  }

  void markSeen(String senderId) {
    _socketService.markMessageSeen(senderId);
  }

  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  void removeSocketListeners() {
    _socketService.removeAllListeners();
  }
}
