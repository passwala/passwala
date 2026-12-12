import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class CommunicateScreen extends StatefulWidget {
  const CommunicateScreen({super.key});

  @override
  State<CommunicateScreen> createState() => _CommunicateScreenState();
}

class _CommunicateScreenState extends State<CommunicateScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Chat', 'Calls', 'Contacts'];

  final List<Map<String, dynamic>> _chats = const [
    {
      'name': 'Amit Shah',
      'message': 'Hey! Are you coming?',
      'time': '10:24 AM',
      'unread': 2,
      'avatarColor': Color(0xFFFF6B00),
      'initials': 'AS',
      'isGroup': false,
    },
    {
      'name': 'Family Group',
      'message': 'Mom: Dinner ready hai',
      'time': 'Yesterday',
      'unread': 1,
      'avatarColor': Color(0xFFF59E0B),
      'initials': 'FG',
      'isGroup': true,
    },
    {
      'name': 'Riya Patel',
      'message': 'Voice message',
      'isVoice': true,
      'time': 'Yesterday',
      'unread': 0,
      'avatarColor': Color(0xFFFF5200),
      'initials': 'RP',
      'isGroup': false,
    },
    {
      'name': 'Office Team',
      'message': 'Meeting at 4 PM',
      'time': 'Yesterday',
      'unread': 0,
      'avatarColor': Color(0xFFFB8C00),
      'initials': 'OT',
      'isGroup': true,
    },
    {
      'name': 'Hardik',
      'message': 'Ok bro 👍',
      'time': 'Monday',
      'unread': 0,
      'avatarColor': Color(0xFF6D4C41),
      'initials': 'H',
      'isGroup': false,
    },
    {
      'name': 'Priya',
      'message': 'See you soon! 😊',
      'time': 'Monday',
      'unread': 0,
      'avatarColor': Color(0xFFC2410C),
      'initials': 'P',
      'isGroup': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Communicate',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Starting new conversation...'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
        backgroundColor: AppColors.primary,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Column(
        children: [
          // Tabs: Chat, Calls, Contacts
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final isSelected = _selectedTabIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTabIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _tabs[index],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 6),

          // Chat List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _chats.length,
              separatorBuilder: (context, idx) => const Divider(
                height: 1,
                indent: 64,
                color: Color(0xFFF5F5F5),
              ),
              itemBuilder: (context, index) {
                final chat = _chats[index];
                final unread = (chat['unread'] as int?) ?? 0;
                final isVoice = (chat['isVoice'] as bool?) ?? false;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: (chat['avatarColor'] as Color).withValues(
                            alpha: 0.15,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: (chat['avatarColor'] as Color).withValues(
                              alpha: 0.3,
                            ),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            chat['isGroup'] == true
                                ? Icons.groups_rounded
                                : Icons.person_rounded,
                            size: 26,
                            color: chat['avatarColor'] as Color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Message Body
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chat['name'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 14.5,
                                fontWeight: unread > 0
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                if (isVoice) ...[
                                  const Icon(
                                    Icons.mic_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Expanded(
                                  child: Text(
                                    chat['message'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      color: unread > 0
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                      fontWeight: unread > 0
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Time & Unread Badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            chat['time'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: unread > 0
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                              fontWeight: unread > 0
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (unread > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$unread',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          else
                            const SizedBox(height: 18),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
