import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_team_member.dart';
import '../../data/vendor_team_store.dart';

/// SCREEN 95 – TEAM MEMBER DETAILS & ROLE PERMISSIONS
/// Granular role management and permission category configuration for staff members.
class VendorTeamMemberDetailsScreen extends StatefulWidget {
  final String memberId;

  const VendorTeamMemberDetailsScreen({super.key, required this.memberId});

  @override
  State<VendorTeamMemberDetailsScreen> createState() =>
      _VendorTeamMemberDetailsScreenState();
}

class _VendorTeamMemberDetailsScreenState
    extends State<VendorTeamMemberDetailsScreen> {
  final VendorTeamStore _store = VendorTeamStore.instance;

  VendorTeamMember? _member;
  late TeamRole _currentRole;
  late Set<TeamPermission> _currentPermissions;

  @override
  void initState() {
    super.initState();
    _loadMember();
  }

  void _loadMember() {
    final member = _store.getMemberById(widget.memberId);
    if (member != null) {
      _member = member;
      _currentRole = member.role;
      _currentPermissions = Set.from(member.permissions);
    }
  }

  void _togglePermission(TeamPermission permission, bool enabled) {
    setState(() {
      if (enabled) {
        _currentPermissions.add(permission);
      } else {
        _currentPermissions.remove(permission);
      }
    });
  }

  void _applyRoleDefaults(TeamRole role) {
    setState(() {
      _currentRole = role;
      _currentPermissions = Set.from(role.defaultPermissions);
    });
  }

  Future<void> _savePermissions() async {
    if (_member == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final name = _member!.name;

    try {
      await _store.updateMemberPermissions(
        id: _member!.id,
        role: _currentRole,
        permissions: _currentPermissions,
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            VendorTeamStore.errorText(e),
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Role & permissions updated for $name.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        backgroundColor: VendorColors.primaryOrange,
        behavior: SnackBarBehavior.floating,
      ),
    );

    navigator.pop();
  }

  void _confirmRemoveMember() {
    if (_member == null) return;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Remove Team Member?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            'Are you sure you want to remove ${_member!.name} from your vendor team preview? This action revokes all local access permissions.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VendorColors.secondaryText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final dialogNav = Navigator.of(ctx);
                try {
                  await _store.removeMember(_member!.id);
                } catch (e) {
                  dialogNav.pop();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        VendorTeamStore.errorText(e),
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                      backgroundColor: const Color(0xFFDC2626),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                dialogNav.pop();
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Team member removed.',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    backgroundColor: const Color(0xFFDC2626),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Remove',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_member == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Member Details'),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Text(
            'Member not found.',
            style: GoogleFonts.poppins(color: VendorColors.secondaryText),
          ),
        ),
      );
    }

    final member = _member!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Member Permissions',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFDC2626),
            ),
            tooltip: 'Remove Member',
            onPressed: _confirmRemoveMember,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Preview Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD8BF)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: Color(0xFFFF6B00),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Staff cannot be given owner-level access.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFC2410C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Member Profile Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: VendorColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: _currentRole.backgroundColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _currentRole.color.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            member.name.isNotEmpty
                                ? member.name[0].toUpperCase()
                                : 'M',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: _currentRole.color,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              member.email,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '+91 ${member.phone} • Added ${member.dateAdded}',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Role Selector
                Text(
                  'Assigned Staff Role',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<TeamRole>(
                      value: _currentRole,
                      isExpanded: true,
                      items: TeamRole.values.map((role) {
                        return DropdownMenuItem<TeamRole>(
                          value: role,
                          child: Text(
                            role.label,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: role.color,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (newRole) {
                        if (newRole != null) {
                          _applyRoleDefaults(newRole);
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Permission Matrix Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Granular Access Controls',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_currentPermissions.length} enabled',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Permissions List
                ...TeamPermission.values.map((permission) {
                  final isEnabled = _currentPermissions.contains(permission);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: permission.isHighSensitivity && isEnabled
                            ? const Color(0xFFFFE0C7)
                            : VendorColors.border,
                      ),
                    ),
                    child: SwitchListTile.adaptive(
                      value: isEnabled,
                      activeTrackColor: permission.isHighSensitivity
                          ? const Color(0xFFD97706)
                          : VendorColors.primaryOrange,
                      onChanged: (val) => _togglePermission(permission, val),
                      secondary: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isEnabled
                              ? (permission.isHighSensitivity
                                    ? const Color(0xFFFFF8F2)
                                    : VendorColors.lightOrange)
                              : VendorColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          permission.icon,
                          size: 19,
                          color: isEnabled
                              ? (permission.isHighSensitivity
                                    ? const Color(0xFFD97706)
                                    : VendorColors.primaryOrange)
                              : VendorColors.secondaryText,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              permission.title,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          ),
                          if (permission.isHighSensitivity)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8F2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFFFE0C7),
                                ),
                              ),
                              child: Text(
                                'Sensitive',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFD97706),
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        permission.description,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // Save Changes Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _savePermissions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VendorColors.primaryOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Save Role & Permissions',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
