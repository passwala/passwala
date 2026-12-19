import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/state/vendor_sync.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../appointments/data/models/vendor_appointment_draft.dart';
import '../../../appointments/data/vendor_appointment_store.dart';
import '../../../appointments/presentation/screens/vendor_appointments_screen.dart';
import '../../../orders/data/models/vendor_order.dart';
import '../../../orders/data/vendor_order_store.dart';
import '../../../orders/presentation/screens/vendor_orders_screen.dart';
import '../../../ticket_orders/data/models/vendor_ticket_order.dart';
import '../../../ticket_orders/data/vendor_ticket_order_store.dart';
import '../../../ticket_orders/presentation/screens/vendor_ticket_orders_screen.dart';
import '../../../ticket_orders/presentation/screens/vendor_ticket_scan_screen.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/vendor_bottom_navigation.dart';
import '../widgets/vendor_tab_router.dart';

enum VendorActivityKind { order, booking, ticket }

/// One customer order, service booking or event ticket, for the activity list.
class VendorActivity {
  final VendorActivityKind kind;
  final DateTime at;
  final String title;
  final String sub;
  final String amount;
  final IconData icon;
  final Widget Function() page;

  const VendorActivity({
    required this.kind,
    required this.at,
    required this.title,
    required this.sub,
    required this.amount,
    required this.icon,
    required this.page,
  });
}

String _rupees(dynamic v) {
  final n = v is num ? v : num.tryParse('${v ?? 0}') ?? 0;
  return n == n.roundToDouble() ? '₹${n.toInt()}' : '₹${n.toStringAsFixed(2)}';
}

/// All customer orders, bookings and tickets, newest first.
List<VendorActivity> vendorActivities(VendorRegistrationDraft draft) {
  return [
    for (final o in VendorOrderStore.instance.orders)
      VendorActivity(
        kind: VendorActivityKind.order,
        at: o.createdAt,
        title: '${o.customerName} • ${o.totalItemCount} item(s)',
        sub: o.status.label,
        amount: _rupees(o.totalAmount),
        icon: Icons.shopping_bag_rounded,
        page: () => VendorOrdersScreen(draft: draft),
      ),
    for (final a in VendorAppointmentStore.instance.appointments)
      VendorActivity(
        kind: VendorActivityKind.booking,
        at: a.createdAt,
        title:
            '${a.customerDetails.customerName} • ${a.serviceDetails.serviceTitle}',
        sub: '${a.status.label} • ${a.timeSlot}',
        amount: '',
        icon: Icons.event_available_rounded,
        page: () => VendorAppointmentsScreen(draft: draft),
      ),
    for (final t in VendorTicketOrderStore.instance.orders)
      VendorActivity(
        kind: VendorActivityKind.ticket,
        at: t.createdAt,
        title: '${t.customerName} • ${t.quantity} ticket(s)',
        sub: '${t.eventTitle} • ${t.status.label}',
        amount: '',
        icon: Icons.confirmation_number_rounded,
        page: () => VendorTicketOrdersScreen(draft: draft),
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}

/// The bottom bar's Activity tab: every order, booking and ticket.
class VendorActivityScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;
  const VendorActivityScreen({super.key, required this.draft});

  @override
  State<VendorActivityScreen> createState() => _VendorActivityScreenState();
}

class _VendorActivityScreenState extends State<VendorActivityScreen> {
  VendorActivityKind? _filter;

  @override
  void initState() {
    super.initState();
    VendorSync.instance.addListener(_changed);
  }

  @override
  void dispose() {
    VendorSync.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  String _when(DateTime t) {
    final l = t.toLocal();
    final now = DateTime.now();
    final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
    final time =
        '$h:${l.minute.toString().padLeft(2, '0')} ${l.hour < 12 ? 'AM' : 'PM'}';
    if (l.year == now.year && l.month == now.month && l.day == now.day) {
      return 'Today, $time';
    }
    return '${l.day}/${l.month}/${l.year}, $time';
  }

  @override
  Widget build(BuildContext context) {
    final isEvent =
        widget.draft.vendorType == VendorCategoryType.eventOrganizer;
    final all = vendorActivities(widget.draft);
    final rows = _filter == null
        ? all
        : all.where((a) => a.kind == _filter).toList();
    final kinds = {for (final a in all) a.kind};

    return Scaffold(
      bottomNavigationBar: VendorBottomNavigation(
        currentIndex: 2,
        onTabSelected: (i) => openVendorTab(context, i, widget.draft),
      ),
      backgroundColor: VendorColors.surfaceSubtle,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          'Activity',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: VendorColors.primaryOrange,
        onRefresh: VendorSync.instance.loadAll,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            if (isEvent) ...[_scanCard(), const SizedBox(height: 14)],
            if (kinds.length > 1) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('All', null, all.length),
                    for (final k in VendorActivityKind.values)
                      if (kinds.contains(k))
                        _chip(
                          switch (k) {
                            VendorActivityKind.order => 'Orders',
                            VendorActivityKind.booking => 'Bookings',
                            VendorActivityKind.ticket => 'Tickets',
                          },
                          k,
                          all.where((a) => a.kind == k).length,
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (rows.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: DashboardEmptyState(
                  icon: Icons.insights_rounded,
                  title: 'No activity yet',
                  message:
                      'New orders and bookings from customers will show up here. Pull down to refresh.',
                ),
              )
            else
              for (final r in rows) _tile(r),
          ],
        ),
      ),
    );
  }

  Widget _scanCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('activity-scan-tickets'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const VendorTicketScanScreen()),
        ),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: VendorColors.primaryGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan tickets at the entry',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Scan the QR on the customer\'s ticket',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, VendorActivityKind? kind, int count) {
    final selected = _filter == kind;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label ($count)'),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filter = kind),
        labelStyle: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : VendorColors.primaryText,
        ),
        selectedColor: VendorColors.primaryOrange,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? VendorColors.primaryOrange : VendorColors.border,
        ),
      ),
    );
  }

  Widget _tile(VendorActivity r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          onTap: () async {
            await Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => r.page()));
            if (mounted) setState(() {});
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: VendorColors.border),
          ),
          leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: VendorColors.lightOrange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(r.icon, color: VendorColors.primaryOrange, size: 20),
          ),
          title: Text(
            r.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${r.sub}\n${_when(r.at)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: VendorColors.secondaryText,
              height: 1.35,
            ),
          ),
          isThreeLine: true,
          trailing: r.amount.isEmpty
              ? const Icon(Icons.chevron_right_rounded)
              : Text(
                  r.amount,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
        ),
      ),
    );
  }
}
