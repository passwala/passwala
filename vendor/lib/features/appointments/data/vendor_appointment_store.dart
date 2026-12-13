import 'package:flutter/material.dart';
import 'models/vendor_appointment_draft.dart';

/// In-memory state store for Service Provider Appointments.
/// Strictly follows the honest data policy: starts with an empty collection.
class VendorAppointmentStore {
  static final VendorAppointmentStore instance =
      VendorAppointmentStore._internal();

  VendorAppointmentStore._internal() {
    _appointments = []; // Strictly empty: no fabricated bookings or customers
  }

  late List<VendorAppointmentDraft> _appointments;

  List<VendorAppointmentDraft> get appointments =>
      List.unmodifiable(_appointments);

  // Honest metrics derived strictly from actual local appointment records (starts at 0)
  int get totalCount => _appointments.length;
  int get pendingCount =>
      _appointments.where((a) => a.status == AppointmentStatus.pending).length;
  int get confirmedCount => _appointments
      .where((a) => a.status == AppointmentStatus.confirmed)
      .length;
  int get inProgressCount => _appointments
      .where((a) => a.status == AppointmentStatus.inProgress)
      .length;
  int get completedCount => _appointments
      .where((a) => a.status == AppointmentStatus.completed)
      .length;
  int get cancelledCount => _appointments
      .where((a) => a.status == AppointmentStatus.cancelled)
      .length;
  int get rejectedCount =>
      _appointments.where((a) => a.status == AppointmentStatus.rejected).length;

  VendorAppointmentDraft? findAppointmentById(String id) {
    final matches = _appointments.where((a) => a.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  void addAppointment(VendorAppointmentDraft appointment) {
    _appointments.add(appointment);
  }

  void updateAppointmentStatus(
    String id,
    AppointmentStatus status, {
    String? notes,
    String? reason,
  }) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _appointments[index];
      final newTimeline = List<AppointmentTimelineEvent>.from(current.timeline);
      newTimeline.add(
        AppointmentTimelineEvent(
          title: 'Status changed to ${status.label}',
          description: notes ?? reason ?? 'Done',
          timestamp: DateTime.now(),
          icon: status.icon,
        ),
      );

      _appointments[index] = current.copyWith(
        status: status,
        vendorNotes: notes ?? current.vendorNotes,
        rejectionReason: reason ?? current.rejectionReason,
        timeline: newTimeline,
        updatedAt: DateTime.now(),
      );
    }
  }

  void rescheduleAppointment(
    String id,
    DateTime newDate,
    String newTimeSlot, {
    String? reason,
    String? notes,
  }) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _appointments[index];
      final newTimeline = List<AppointmentTimelineEvent>.from(current.timeline);
      newTimeline.add(
        AppointmentTimelineEvent(
          title: 'Rescheduled',
          description:
              'Proposed new slot: ${newDate.day}/${newDate.month}/${newDate.year} ($newTimeSlot). Status remains ${current.status.label}. ${notes ?? reason ?? ""}'
                  .trim(),
          timestamp: DateTime.now(),
          icon: Icons.schedule_send_rounded,
        ),
      );

      _appointments[index] = current.copyWith(
        appointmentDate: newDate,
        timeSlot: newTimeSlot,
        status: current.status,
        vendorNotes: notes ?? current.vendorNotes,
        timeline: newTimeline,
        updatedAt: DateTime.now(),
      );
    }
  }

  void completeAppointment(
    String id, {
    String? completionNotes,
    String? vendorRemarks,
  }) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _appointments[index];
      final newTimeline = List<AppointmentTimelineEvent>.from(current.timeline);
      newTimeline.add(
        AppointmentTimelineEvent(
          title: 'Service Completed',
          description:
              completionNotes ??
              vendorRemarks ??
              'Marked as completed locally.',
          timestamp: DateTime.now(),
          icon: AppointmentStatus.completed.icon,
        ),
      );

      _appointments[index] = current.copyWith(
        status: AppointmentStatus.completed,
        vendorNotes: vendorRemarks ?? current.vendorNotes,
        timeline: newTimeline,
        updatedAt: DateTime.now(),
      );
    }
  }

  void deleteAppointment(String id) {
    _appointments.removeWhere((a) => a.id == id);
  }

  /// Replaces everything with the list from the server.
  void replaceAll(List<VendorAppointmentDraft> items) {
    _appointments = List.of(items);
  }

  /// Adds or replaces one item (matched by id).
  void upsert(VendorAppointmentDraft item) {
    final i = _appointments.indexWhere((x) => x.id == item.id);
    if (i == -1) {
      _appointments.insert(0, item);
    } else {
      _appointments[i] = item;
    }
  }
}
