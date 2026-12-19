import 'package:flutter/material.dart';
import 'models/vendor_inquiry.dart';
import 'models/vendor_message.dart';
import 'models/vendor_notification.dart';
import 'models/vendor_notification_settings.dart';

/// In-memory state store for customer communications, inquiries, and notifications.
/// Strictly conforms to Passwala's Honest Data Policy:
/// Starts with zero messages, zero fake inquiries, zero fabricated notifications.
class VendorCommunicationStore extends ChangeNotifier {
  VendorCommunicationStore._();
  static final VendorCommunicationStore instance = VendorCommunicationStore._();

  final List<VendorConversation> _conversations = [];
  final List<VendorInquiry> _inquiries = [];
  final List<VendorNotificationItem> _notifications = [];
  VendorNotificationSettings _settings = const VendorNotificationSettings();

  List<VendorConversation> get conversations =>
      List.unmodifiable(_conversations);
  List<VendorInquiry> get inquiries => List.unmodifiable(_inquiries);
  List<VendorNotificationItem> get notifications =>
      List.unmodifiable(_notifications);
  VendorNotificationSettings get settings => _settings;

  // Unread metrics derived from actual records
  int get totalConversationsCount => _conversations.length;
  int get unreadConversationsCount =>
      _conversations.where((c) => c.unreadCount > 0).length;

  int get totalInquiriesCount => _inquiries.length;
  int get newInquiriesCount =>
      _inquiries.where((i) => i.status == InquiryStatus.newInquiry).length;
  int get inProgressInquiriesCount =>
      _inquiries.where((i) => i.status == InquiryStatus.inProgress).length;
  int get resolvedInquiriesCount =>
      _inquiries.where((i) => i.status == InquiryStatus.resolved).length;

  int get totalNotificationsCount => _notifications.length;
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  VendorConversation? getConversationById(String id) {
    try {
      return _conversations.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  VendorInquiry? getInquiryById(String id) {
    try {
      return _inquiries.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Empties conversations, inquiries and notifications (logout / account delete).
  void clear() {
    _conversations.clear();
    _inquiries.clear();
    _notifications.clear();
    _settings = const VendorNotificationSettings();
  }

  void sendMessagePreview({
    required String conversationId,
    required String text,
  }) {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      final current = _conversations[index];
      final newMsg = VendorMessage(
        id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
        conversationId: conversationId,
        senderId: 'vendor_self',
        isFromVendor: true,
        text: text.trim(),
        timestamp: DateTime.now(),
        isRead: true,
        status: 'sent',
      );

      final updatedMessages = List<VendorMessage>.from(current.messages)
        ..add(newMsg);

      _conversations[index] = current.copyWith(
        messages: updatedMessages,
        lastMessage: text.trim(),
        lastMessageTime: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void updateInquiryStatus(
    String id,
    InquiryStatus newStatus, {
    String? resolutionNotes,
  }) {
    final index = _inquiries.indexWhere((i) => i.id == id);
    if (index != -1) {
      final current = _inquiries[index];
      _inquiries[index] = current.copyWith(
        status: newStatus,
        resolutionNotes: resolutionNotes ?? current.resolutionNotes,
      );
      notifyListeners();
    }
  }

  /// Adds a real notification (new order, booking...) to the top of the list.
  void addNotification(VendorNotificationItem item) {
    if (_notifications.any((n) => n.id == item.id)) return;
    _notifications.insert(0, item);
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void updateSettings(VendorNotificationSettings newSettings) {
    _settings = newSettings;
    notifyListeners();
  }

  void resetSettingsToDefault() {
    _settings = const VendorNotificationSettings();
    notifyListeners();
  }
}
