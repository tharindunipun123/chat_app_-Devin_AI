import 'package:chat_app/models/message_model.dart';
import 'package:chat_app/models/user_model.dart';

class ConversationModel {
  final UserModel user;
  final MessageModel lastMessage;
  final int unreadCount;

  ConversationModel({
    required this.user,
    required this.lastMessage,
    this.unreadCount = 0,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      user: UserModel.fromJson(json['userInfo'] as Map<String, dynamic>),
      lastMessage:
          MessageModel.fromJson(json['lastMessage'] as Map<String, dynamic>),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}
