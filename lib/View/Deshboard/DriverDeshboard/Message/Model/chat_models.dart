class RoleModel {
  final dynamic id;
  final String name;

  RoleModel({
    this.id,
    required this.name,
  });

  String get roleKey => name.toUpperCase().trim();

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: json['id'],
      name: (json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class ChatMessageModel {
  final dynamic id;
  final dynamic senderId;
  final String? senderRole;
  final dynamic receiverId;
  final String? receiverRole;
  final String content;
  final String messageType;
  final DateTime? createdAt;
  bool isRead;
  String status; // 'SENT', 'DELIVERED', 'READ'

  ChatMessageModel({
    this.id,
    this.senderId,
    this.senderRole,
    this.receiverId,
    this.receiverRole,
    required this.content,
    this.messageType = 'text',
    this.createdAt,
    this.isRead = false,
    this.status = 'SENT',
  });

  bool isSentByMe(dynamic myDriverId) {
    final role = (senderRole ?? '').toUpperCase().trim();
    if (role == 'DRIVER') {
      if (myDriverId != null && senderId != null) {
        return senderId.toString() == myDriverId.toString();
      }
      return true;
    }
    return false;
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final rawDate = json['created_at'] ?? json['createdAt'];
    if (rawDate != null) {
      if (rawDate is DateTime) {
        parsedDate = rawDate;
      } else if (rawDate is int) {
        parsedDate = DateTime.fromMillisecondsSinceEpoch(rawDate);
      } else if (rawDate is String) {
        try {
          parsedDate = DateTime.parse(rawDate);
        } catch (_) {}
      }
    }

    final bool readStatus = json['is_read'] == true ||
        json['is_read'] == 1 ||
        json['is_read'] == '1' ||
        json['status'] == 'READ';

    String messageStatus = (json['status'] ?? 'SENT').toString().toUpperCase();
    if (readStatus) {
      messageStatus = 'READ';
    }

    return ChatMessageModel(
      id: json['id'],
      senderId: json['sender_id'] ?? json['senderId'],
      senderRole: json['sender_role'] ?? json['senderRole'],
      receiverId: json['receiver_id'] ?? json['receiverId'],
      receiverRole: json['receiver_role'] ?? json['receiverRole'],
      content: (json['content'] ?? json['message'] ?? '').toString(),
      messageType: (json['message_type'] ?? 'text').toString(),
      createdAt: parsedDate ?? DateTime.now(),
      isRead: readStatus,
      status: messageStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'sender_role': senderRole,
      'receiver_id': receiverId,
      'receiver_role': receiverRole,
      'content': content,
      'message_type': messageType,
      'created_at': createdAt?.toIso8601String(),
      'is_read': isRead,
      'status': status,
    };
  }
}
