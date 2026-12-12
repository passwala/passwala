import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_message.dart';
import '../../data/vendor_communication_store.dart';

/// SCREEN 82 – CUSTOMER CONVERSATION DETAILS
/// Interactive chat preview interface for customer communications.
class VendorConversationDetailsScreen extends StatefulWidget {
  final String conversationId;

  const VendorConversationDetailsScreen({
    super.key,
    required this.conversationId,
  });

  @override
  State<VendorConversationDetailsScreen> createState() =>
      _VendorConversationDetailsScreenState();
}

class _VendorConversationDetailsScreenState
    extends State<VendorConversationDetailsScreen> {
  final VendorCommunicationStore _store = VendorCommunicationStore.instance;
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _textController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _store.sendMessagePreview(
      conversationId: widget.conversationId,
      text: text,
    );

    _textController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Message posted in local preview mode (No live dispatch).',
        ),
        backgroundColor: VendorColors.primaryOrange,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final conversation = _store.getConversationById(widget.conversationId);

    if (conversation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Conversation')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 48,
                  color: VendorColors.warning,
                ),
                const SizedBox(height: 16),
                Text(
                  'Conversation Not Found',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The requested conversation thread does not exist in local records.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Inbox'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: VendorColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  conversation.customerName.isNotEmpty
                      ? conversation.customerName[0].toUpperCase()
                      : 'C',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryOrange,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.customerName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${conversation.channel} Channel • Demo Preview',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Notice banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                color: VendorColors.lightOrange,
                child: Text(
                  'Preview Conversation: External customer messaging and push notifications are disabled.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: VendorColors.primaryOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Message Timeline
              Expanded(
                child: conversation.messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.question_answer_outlined,
                                size: 36,
                                color: VendorColors.tertiaryText,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No Messages in Thread',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Type a message below to test the local conversation composer.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: conversation.messages.length,
                        itemBuilder: (context, index) {
                          final msg = conversation.messages[index];
                          return _buildMessageBubble(msg);
                        },
                      ),
              ),

              // Message Input Composer
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: VendorColors.border)),
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: VendorColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: VendorColors.borderSubtle),
                          ),
                          child: TextField(
                            controller: _textController,
                            style:
                                GoogleFonts.plusJakartaSans(fontSize: 13.5),
                            decoration: InputDecoration(
                              hintText: 'Type a reply (Preview mode)...',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: VendorColors.tertiaryText,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _sendMessage,
                        icon: const Icon(
                          Icons.send_rounded,
                          color: VendorColors.primaryOrange,
                          size: 22,
                        ),
                        tooltip: 'Send Preview Message',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(VendorMessage msg) {
    final isVendor = msg.isFromVendor;

    return Align(
      alignment: isVendor ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isVendor ? VendorColors.primaryOrange : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isVendor ? 16 : 4),
            bottomRight: Radius.circular(isVendor ? 4 : 16),
          ),
          border: isVendor ? null : Border.all(color: VendorColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isVendor ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: isVendor ? Colors.white : VendorColors.primaryText,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(msg.timestamp),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: isVendor
                    ? Colors.white.withValues(alpha: 0.8)
                    : VendorColors.tertiaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hr = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hr:$min $ampm';
  }
}
