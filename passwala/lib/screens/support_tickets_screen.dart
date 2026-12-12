import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/support_ticket_model.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import 'live_support_chat_screen.dart';

/// Passwala – Screen 113: Support Ticket History
///
/// Interface for reviewing customer assistance requests, grievance tickets,
/// and resolution histories.
///
/// STRICT RULES:
/// - Only displays verified genuine support tickets (session empty by default).
/// - Zero fabricated ticket numbers, synthetic agent names, or dummy resolution logs.
/// - Connects to Screen 114 for support assistant chat preview.
class SupportTicketsScreen extends StatefulWidget {
  final List<SupportTicketModel>? initialTickets;

  const SupportTicketsScreen({super.key, this.initialTickets});

  @override
  State<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<SupportTicketsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = ['All', 'Open', 'In Progress', 'Resolved'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    if (widget.initialTickets == null) _loadFromServer();
  }

  List<SupportTicketModel>? _serverTickets;

  Future<void> _loadFromServer() async {
    final api = ApiService();
    if (!await api.hasServerSession()) return;
    final r = await api.getSupportTickets();
    if (!mounted || !r.ok) return;
    setState(() {
      _serverTickets = (r.data['tickets'] as List? ?? []).map((raw) {
        final t = Map<String, dynamic>.from(raw);
        return SupportTicketModel(
          ticketId: t['reference']?.toString() ?? '',
          subject: t['subject']?.toString() ?? '',
          category: 'General',
          description: t['description']?.toString() ?? '',
          status: switch (t['status']) {
            'in_progress' => 'In Progress',
            'resolved' => 'Resolved',
            _ => 'Open',
          },
          createdAt: Fmt.parse(t['created_at']) ?? DateTime.now(),
          lastUpdated: Fmt.parse(t['updated_at']),
        );
      }).toList();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<SupportTicketModel> _getTickets(String tab) {
    final all =
        widget.initialTickets ?? _serverTickets ?? SupportTicketSession.tickets;
    if (tab == 'All') return all;
    return all
        .where((t) => t.status.toLowerCase() == tab.toLowerCase())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final content = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF171717)),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Support Requests',
              style: GoogleFonts.poppins(
                color: const Color(0xFF171717),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Ticket History & Audit',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6B6B6B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.primary,
            ),
            tooltip: 'Live Support Assistant',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LiveSupportChatScreen(),
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: const Color(0xFF6B6B6B),
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Integration Notice
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFFFFF1E6),
            child: Row(
              children: [
                const Icon(
                  Icons.support_agent_rounded,
                  size: 18,
                  color: Color(0xFFFF6B00),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Support tickets are processed by verified Passwala customer care coordinators.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9A3412),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _tabs.map((tab) {
                final list = _getTickets(tab);
                if (list.isEmpty) {
                  return _buildEmptyState(tab);
                }
                return _buildTicketList(list);
              }).toList(),
            ),
          ),
        ],
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFEDEDED),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: content,
          ),
        ),
      );
    }

    return content;
  }

  Widget _buildEmptyState(String tabName) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.confirmation_number_outlined,
                size: 52,
                color: Color(0xFF9E9E9E),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No $tabName Support Requests',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Passwala strictly avoids generating fake support tickets, simulated response delays, or artificial ticket numbers. When you raise an assistance inquiry on the live platform, its audit trail and resolution timeline will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF6B6B6B),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LiveSupportChatScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
              label: const Text('Support Assistant Preview'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketList(List<SupportTicketModel> list) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ticket = list[index];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEDED)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ticket #${ticket.ticketId}',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: ticket.status.toLowerCase() == 'open'
                          ? const Color(0xFFFFF1E6)
                          : ticket.status.toLowerCase() == 'in progress'
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      ticket.status,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: ticket.status.toLowerCase() == 'open'
                            ? AppColors.primary
                            : ticket.status.toLowerCase() == 'in progress'
                            ? const Color(0xFFB45309)
                            : const Color(0xFF047857),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Text(
                ticket.subject,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ticket.description,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF525252),
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ticket.category,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF525252),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${ticket.createdAt.day}/${ticket.createdAt.month}/${ticket.createdAt.year}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
