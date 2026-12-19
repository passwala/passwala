import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_team_member.dart';
import '../../data/vendor_team_store.dart';
import '../widgets/team_member_card.dart';
import 'vendor_team_member_details_screen.dart';

/// SCREEN 94 – TEAM MEMBERS MANAGEMENT
/// Dashboard displaying team members, role filters, search, and local preview invitation flow.
class VendorTeamMembersScreen extends StatefulWidget {
  const VendorTeamMembersScreen({super.key});

  @override
  State<VendorTeamMembersScreen> createState() =>
      _VendorTeamMembersScreenState();
}

class _VendorTeamMembersScreenState extends State<VendorTeamMembersScreen> {
  final VendorTeamStore _store = VendorTeamStore.instance;

  String _searchQuery = '';
  TeamRole? _selectedRoleFilter;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
    _store.load();
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  List<VendorTeamMember> get _filteredMembers {
    return _store.members.where((member) {
      if (_selectedRoleFilter != null && member.role != _selectedRoleFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesName = member.name.toLowerCase().contains(query);
        final matchesEmail = member.email.toLowerCase().contains(query);
        final matchesRole = member.role.label.toLowerCase().contains(query);
        return matchesName || matchesEmail || matchesRole;
      }
      return true;
    }).toList();
  }

  void _showAddMemberModal() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    TeamRole selectedRole = TeamRole.operations;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: VendorColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Add Team Member',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add a staff member and choose what they can access.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Name
                      _buildModalLabel('Staff Full Name *'),
                      TextFormField(
                        controller: nameController,
                        decoration: _modalInputDecoration(
                          'Staff member name',
                          Icons.person_outline_rounded,
                        ),
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Email
                      _buildModalLabel('Email Address *'),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _modalInputDecoration(
                          'staff@domain.com',
                          Icons.mail_outline_rounded,
                        ),
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return 'Enter valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Mobile
                      _buildModalLabel('Mobile Number *'),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _modalInputDecoration(
                          '10-digit number',
                          (!kIsWeb && Platform.isIOS)
                              ? Icons.smartphone_rounded
                              : Icons.phone_android_rounded,
                          prefix: '+91 ',
                        ),
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Mobile is required';
                          }
                          if (v.trim().length != 10) {
                            return 'Enter 10-digit number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Role
                      _buildModalLabel('Assigned Role *'),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: VendorColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<TeamRole>(
                            value: selectedRole,
                            isExpanded: true,
                            items: TeamRole.values.map((role) {
                              return DropdownMenuItem<TeamRole>(
                                value: role,
                                child: Text(
                                  role.label,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    color: VendorColors.primaryText,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (r) {
                              if (r != null) {
                                setModalState(() => selectedRole = r);
                              }
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final messenger = ScaffoldMessenger.of(context);
                            final navigator = Navigator.of(ctx);
                            try {
                              await _store.addMember(
                                name: nameController.text.trim(),
                                email: emailController.text.trim(),
                                phone: phoneController.text.trim(),
                                role: selectedRole,
                              );
                              navigator.pop();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Team member added.',
                                    style: GoogleFonts.poppins(fontSize: 13),
                                  ),
                                  backgroundColor: VendorColors.primaryOrange,
                                  behavior: SnackBarBehavior.floating,
                                ),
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
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: VendorColors.primaryOrange,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Add Member',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModalLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 5),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  InputDecoration _modalInputDecoration(
    String hint,
    IconData icon, {
    String? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefix,
      prefixIcon: Icon(icon, size: 18, color: VendorColors.secondaryText),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: VendorColors.primaryOrange,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = _filteredMembers;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Team Management',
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
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Notice Banner
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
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
                          'Staff invites are sent once your account is approved.',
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
              ),

              // Search & Filter Section
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (val) =>
                          setState(() => _searchQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'Search staff by name or email...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: VendorColors.secondaryText,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.primaryOrange,
                            width: 1.5,
                          ),
                        ),
                      ),
                      style: GoogleFonts.poppins(fontSize: 13.5),
                    ),
                    const SizedBox(height: 10),

                    // Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            'All Staff (${_store.totalMembersCount})',
                            null,
                          ),
                          ...TeamRole.values.map((role) {
                            final count = _store.members
                                .where((m) => m.role == role)
                                .length;
                            return _buildFilterChip(
                              '${role.label} ($count)',
                              role,
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Members List or Empty State
              Expanded(
                child: members.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: members.length,
                        itemBuilder: (context, index) {
                          final member = members[index];
                          return TeamMemberCard(
                            member: member,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VendorTeamMemberDetailsScreen(
                                        memberId: member.id,
                                      ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      // One add button: this one when there are members, the big one in the empty
      // state otherwise (before: three buttons doing the same thing).
      floatingActionButton: _store.members.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _showAddMemberModal,
              backgroundColor: VendorColors.primaryOrange,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'Add Member',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
    );
  }

  Widget _buildFilterChip(String label, TeamRole? role) {
    final isSelected = _selectedRoleFilter == role;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : VendorColors.primaryText,
          ),
        ),
        selected: isSelected,
        selectedColor: VendorColors.primaryOrange,
        backgroundColor: Colors.white,
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected
                ? VendorColors.primaryOrange
                : VendorColors.border,
          ),
        ),
        onSelected: (_) {
          setState(() {
            _selectedRoleFilter = isSelected ? null : role;
          });
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: VendorColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.group_outlined,
                size: 36,
                color: VendorColors.primaryOrange,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _searchQuery.isNotEmpty || _selectedRoleFilter != null
                  ? 'No matching team members'
                  : 'No Team Members Added',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _searchQuery.isNotEmpty || _selectedRoleFilter != null
                  ? 'Try adjusting your search query or role filter.'
                  : 'Add cashiers, managers or staff and choose what they can do.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: VendorColors.secondaryText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _showAddMemberModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: VendorColors.primaryOrange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(
                Icons.add_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: Text(
                'Add First Team Member',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
