import 'package:flutter/material.dart';
import 'models/vendor_team_member.dart';

/// In-memory store for vendor staff and role-based permissions.
/// Strictly conforms to Passwala's Honest Data Policy:
/// Starts with zero staff members, zero fake invitations, zero assumed roles.
class VendorTeamStore extends ChangeNotifier {
  VendorTeamStore._();
  static final VendorTeamStore instance = VendorTeamStore._();

  final List<VendorTeamMember> _members = [];

  List<VendorTeamMember> get members => List.unmodifiable(_members);

  int get totalMembersCount => _members.length;

  int get activeMembersCount =>
      _members.where((m) => m.status == MemberStatus.activePreview).length;

  int get pendingInvitesCount => _members
      .where((m) => m.status == MemberStatus.invitePendingPreview)
      .length;

  VendorTeamMember? getMemberById(String id) {
    try {
      return _members.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Empties team members (logout / account delete).
  void clear() {
    _members.clear();
  }

  void addMemberPreview({
    required String name,
    required String email,
    required String phone,
    required TeamRole role,
    Set<TeamPermission>? customPermissions,
  }) {
    final permissions = customPermissions ?? role.defaultPermissions;
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    final newMember = VendorTeamMember(
      id: 'MEM-${now.millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      role: role,
      permissions: permissions,
      dateAdded: dateStr,
      status: MemberStatus.activePreview,
    );

    _members.insert(0, newMember);
    notifyListeners();
  }

  void updateMemberPermissions({
    required String id,
    required TeamRole role,
    required Set<TeamPermission> permissions,
  }) {
    final index = _members.indexWhere((m) => m.id == id);
    if (index != -1) {
      _members[index] = _members[index].copyWith(
        role: role,
        permissions: permissions,
      );
      notifyListeners();
    }
  }

  void removeMember(String id) {
    _members.removeWhere((m) => m.id == id);
    notifyListeners();
  }
}
