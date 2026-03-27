class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String message;
  final String type;
  final bool seen;
  final bool delivered;
  final DateTime createdAt;
  final String? senderName;
  final String? senderImage;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    this.type = 'text',
    this.seen = false,
    this.delivered = false,
    required this.createdAt,
    this.senderName,
    this.senderImage,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    String senderId;
    String? senderName;
    String? senderImage;
    String receiverId;

    // Handle populated sender
    if (json['senderId'] is Map) {
      final sender = json['senderId'] as Map<String, dynamic>;
      senderId = sender['_id'] as String;
      senderName = sender['name'] as String?;
      senderImage = sender['profileImage'] as String?;
    } else {
      senderId = json['senderId'] as String;
    }

    // Handle populated receiver
    if (json['receiverId'] is Map) {
      final receiver = json['receiverId'] as Map<String, dynamic>;
      receiverId = receiver['_id'] as String;
    } else {
      receiverId = json['receiverId'] as String;
    }

    return MessageModel(
      id: json['_id'] as String,
      senderId: senderId,
      receiverId: receiverId,
      message: json['message'] as String,
      type: (json['type'] as String?) ?? 'text',
      seen: (json['seen'] as bool?) ?? false,
      delivered: (json['delivered'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      senderName: senderName,
      senderImage: senderImage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'type': type,
      'seen': seen,
      'delivered': delivered,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
