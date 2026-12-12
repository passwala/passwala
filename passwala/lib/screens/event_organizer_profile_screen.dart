import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/event_model.dart';
import 'event_details_screen.dart';

/// Screen 92 – Event Organizer Profile
///
/// Features:
/// 1. Organizer avatar placeholder & name.
/// 2. About/bio section for the event host.
/// 3. Genuine contact info when supplied (email/phone).
/// 4. Local preview Follow toggle with feedback notice.
/// 5. Organizer's event listing section (honest list or empty state).
/// 6. Strict zero-fake data policy: no invented follower stats or fabricated ratings.
/// 7. Responsive desktop container wrapper (> 600px).
class EventOrganizerProfileScreen extends StatefulWidget {
  final String organizerName;
  final String? organizerContact;
  final EventModel? initialEvent;

  const EventOrganizerProfileScreen({
    super.key,
    required this.organizerName,
    this.organizerContact,
    this.initialEvent,
  });

  @override
  State<EventOrganizerProfileScreen> createState() =>
      _EventOrganizerProfileScreenState();
}

class _EventOrganizerProfileScreenState
    extends State<EventOrganizerProfileScreen> {
  bool _isFollowing = false;

  void _toggleFollow() {
    setState(() {
      _isFollowing = !_isFollowing;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFollowing
              ? 'Following ${widget.organizerName} (Local Preview)'
              : 'Unfollowed ${widget.organizerName} (Local Preview)',
          style: GoogleFonts.poppins(fontSize: 12.5),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final events = widget.initialEvent != null
        ? [widget.initialEvent!]
        : <EventModel>[];

    final Widget content = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Organizer Profile',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            Text(
              'Public Profile Preview',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Organizer Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFD8BF),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.corporate_fare_rounded,
                      color: AppColors.primary,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.organizerName,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF171717),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Event Host & Community Partner',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Follow Button
                  OutlinedButton.icon(
                    onPressed: _toggleFollow,
                    icon: Icon(
                      _isFollowing ? Icons.check_rounded : Icons.add_rounded,
                      size: 16,
                      color: _isFollowing
                          ? const Color(0xFF16A34A)
                          : AppColors.primary,
                    ),
                    label: Text(
                      _isFollowing ? 'Following (Preview)' : 'Follow Organizer',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _isFollowing
                            ? const Color(0xFF16A34A)
                            : AppColors.primary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: _isFollowing
                            ? const Color(0xFF16A34A)
                            : AppColors.primary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // About Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About Organizer',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Local event organizer hosting live experiences, workshops, and community showcases on Passwala. All schedules and registrations are curated directly by this partner.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: const Color(0xFF525252),
                      height: 1.45,
                    ),
                  ),

                  if (widget.organizerContact != null &&
                      widget.organizerContact!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFEDEDED)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.contact_support_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Contact: ${widget.organizerContact}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF404040),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Hosted Events Section
            Text(
              'Hosted Events',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 12),

            if (events.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.event_busy_rounded,
                      color: Color(0xFF9E9E9E),
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No other active events scheduled',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF525252),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upcoming schedules from this organizer will appear here.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: const Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...events.map((ev) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.festival_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ev.title,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF171717),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${ev.category} • ${ev.venue ?? "City Venue"}',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: const Color(0xFF6B6B6B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Color(0xFF9E9E9E),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EventDetailsScreen(
                                event: ev,
                                location: ev.city ?? 'Local City',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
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
}
