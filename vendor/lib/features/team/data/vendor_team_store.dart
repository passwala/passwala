import 'package:flutter/material.dart';

import '../../../core/api/vendor_api.dart';
import 'models/vendor_team_member.dart';

/// Staff of this business account. The list is kept on the server; this store
/// keeps a copy for the screens and changes it only after the server saved.
class VendorTeamStore extends ChangeNotifier {
  VendorTeamStore._();
  static final VendorTeamStore instance = VendorTeamStore._();

  final List<VendorTeamMember> _members = [];
  bool loading = false;
  String? lastError;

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

  /// A message for the user when a team change fails.
  static String errorText(Object e) {
    if (e is VendorApiException) return e.message;
    return 'Could not save. Check your internet connection and try again.';
  }

  /// Loads the team from the server.
  Future<void> load() async {
    if (!VendorApi.instance.isLoggedIn || loading) return;
    loading = true;
    lastError = null;
    notifyListeners();
    try {
      final rows = await VendorApi.instance.teamMembers();
      _members
        ..clear()
        ..addAll(rows.map(_fromJson));
    } catch (e) {
      lastError = errorText(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Adds a member on the server, then in the list. Throws a message on failure.
  Future<void> addMember({
    required String name,
    required String email,
    required String phone,
    required TeamRole role,
    Set<TeamPermission>? customPermissions,
  }) async {
    final permissions = customPermissions ?? role.defaultPermissions;
    final row = await VendorApi.instance.addTeamMember({
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'permissions': permissions.map((p) => p.name).toList(),
    });
    _members.insert(0, _fromJson(row));
    notifyListeners();
  }

  Future<void> updateMemberPermissions({
    required String id,
    required TeamRole role,
    required Set<TeamPermission> permissions,
  }) async {
    final row = await VendorApi.instance.updateTeamMember(id, {
      'role': role.name,
      'permissions': permissions.map((p) => p.name).toList(),
    });
    final index = _members.indexWhere((m) => m.id == id);
    if (index != -1) _members[index] = _fromJson(row);
    notifyListeners();
  }

  Future<void> removeMember(String id) async {
    await VendorApi.instance.removeTeamMember(id);
    _members.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  /// Empties the team on this device (logout / account delete).
  void clear() {
    _members.clear();
    lastError = null;
  }

  VendorTeamMember _fromJson(Map<String, dynamic> j) {
    final created = DateTime.tryParse('${j['createdAt'] ?? ''}')?.toLocal();
    final dateAdded = created == null
        ? ''
        : '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year}';
    final role = TeamRole.values.firstWhere(
      (r) => r.name == j['role'],
      orElse: () => TeamRole.custom,
    );
    final permissions = <TeamPermission>{
      for (final p in (j['permissions'] as List? ?? const []))
        for (final tp in TeamPermission.values)
          if (tp.name == p) tp,
    };
    return VendorTeamMember(
      id: '${j['id']}',
      name: '${j['name'] ?? ''}',
      email: '${j['email'] ?? ''}',
      phone: '${j['phone'] ?? ''}',
      role: role,
      permissions: permissions,
      dateAdded: dateAdded,
      status: j['status'] == 'active'
          ? MemberStatus.activePreview
          : MemberStatus.invitePendingPreview,
    );
  }
}
