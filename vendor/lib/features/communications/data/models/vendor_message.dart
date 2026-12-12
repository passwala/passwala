/// Represents an individual chat message in a conversation.
class VendorMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final bool isFromVendor;
  final String text;
  final DateTime timestamp;
  final bool isRead;
  final String status; // 'sent', 'delivered', 'read'

  const VendorMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.isFromVendor,
    required this.text,
    required this.timestamp,
    this.isRead = true,
    this.status = 'sent',
  });

  VendorMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    bool? isFromVendor,
    String? text,
    DateTime? timestamp,
    bool? isRead,
    String? status,
  }) {
    return VendorMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      isFromVendor: isFromVendor ?? this.isFromVendor,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
    );
  }
}

/// Represents a customer message thread in the vendor inbox.
class VendorConversation {
  final String id;
  final String customerName;
  final String? customerAvatar;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final String channel; // 'Inquiry', 'Order', 'Support'
  final List<VendorMessage> messages;

  const VendorConversation({
    required this.id,
    required this.customerName,
    this.customerAvatar,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.channel = 'Inquiry',
    this.messages = const [],
  });

  VendorConversation copyWith({
    String? id,
    String? customerName,
    String? customerAvatar,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    String? channel,
    List<VendorMessage>? messages,
  }) {
    return VendorConversation(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerAvatar: customerAvatar ?? this.customerAvatar,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      channel: channel ?? this.channel,
      messages: messages ?? this.messages,
    );
  }
}
