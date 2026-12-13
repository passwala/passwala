import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PersonalInformationScreen extends StatefulWidget {
  final String? initialName;
  final String? initialEmail;
  final String? initialPhone;
  final String? initialDob;
  final String? initialGender;

  const PersonalInformationScreen({
    super.key,
    this.initialName,
    this.initialEmail,
    this.initialPhone,
    this.initialDob,
    this.initialGender,
  });

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  bool _hasChanges = false;

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _dobController;
  String _selectedGender = 'Not Specified';

  final List<String> _genderOptions = [
    'Not Specified',
    'Male',
    'Female',
    'Other',
  ];

  // Backup copies for reverting on cancel
  late String _backupName;
  late String _backupEmail;
  late String _backupPhone;
  late String _backupDob;
  late String _backupGender;

  @override
  void initState() {
    super.initState();
    _backupName = widget.initialName ?? '';
    _backupEmail = widget.initialEmail ?? '';
    _backupPhone = widget.initialPhone ?? '';
    _backupDob = widget.initialDob ?? '';
    _backupGender = widget.initialGender ?? 'Not Specified';

    _nameController = TextEditingController(text: _backupName);
    _emailController = TextEditingController(text: _backupEmail);
    _phoneController = TextEditingController(text: _backupPhone);
    _dobController = TextEditingController(text: _backupDob);
    _selectedGender = _genderOptions.contains(_backupGender)
        ? _backupGender
        : 'Not Specified';

    _nameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
    _dobController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (!_isEditing) return;
    final changed =
        _nameController.text != _backupName ||
        _emailController.text != _backupEmail ||
        _phoneController.text != _backupPhone ||
        _dobController.text != _backupDob ||
        _selectedGender != _backupGender;
    if (changed != _hasChanges) {
      setState(() {
        _hasChanges = changed;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    if (!_isEditing) return;
    final now = DateTime.now();
    final initialDate = DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1920),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF6B00),
              onPrimary: Colors.white,
              onSurface: Color(0xFF171717),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      setState(() {
        _dobController.text = formatted;
        _onFieldChanged();
      });
    }
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
      _hasChanges = false;
    });
  }

  void _cancelEditing() {
    if (_hasChanges) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Discard Changes?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          content: Text(
            'You have unsaved edits. Are you sure you want to discard them?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF666666),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Keep Editing',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _revertChanges();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Discard',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _isEditing = false;
      });
    }
  }

  void _revertChanges() {
    setState(() {
      _nameController.text = _backupName;
      _emailController.text = _backupEmail;
      _phoneController.text = _backupPhone;
      _dobController.text = _backupDob;
      _selectedGender = _backupGender;
      _isEditing = false;
      _hasChanges = false;
    });
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _backupName = _nameController.text.trim();
        _backupEmail = _emailController.text.trim();
        _backupPhone = _phoneController.text.trim();
        _backupDob = _dobController.text.trim();
        _backupGender = _selectedGender;
        _isEditing = false;
        _hasChanges = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Profile updated in frontend preview memory.',
            style: GoogleFonts.poppins(fontSize: 12.5),
          ),
          backgroundColor: const Color(0xFF171717),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<bool> _handleWillPop() async {
    if (_isEditing && _hasChanges) {
      final shouldDiscard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Unsaved Changes',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          content: Text(
            'You have unsaved profile changes. Do you want to discard them and leave?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF666666),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Stay',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Discard & Leave',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
      return shouldDiscard ?? false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    Widget body = PopScope(
      canPop: !_isEditing || !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handleWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: Color(0xFF171717),
            ),
            onPressed: () async {
              final canLeave = await _handleWillPop();
              if (canLeave && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(
            'Personal Information',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          actions: [
            if (!_isEditing)
              TextButton.icon(
                onPressed: _startEditing,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: Color(0xFFFF6B00),
                ),
                label: Text(
                  'Edit',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF6B00),
                  ),
                ),
              )
            else
              TextButton(
                onPressed: _cancelEditing,
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
              ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: const Color(0xFFEDEDED), height: 1),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 20.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Notice Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFD8BF)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFFFF6B00),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Profile changes are currently preview-only and are not saved to an account.',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: const Color(0xFF171717),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Avatar Placeholder Section
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1E6),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFFD8BF),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            size: 44,
                            color: Color(0xFFFF6B00),
                          ),
                        ),
                        if (_isEditing)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: InkWell(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Avatar upload will be available after cloud storage integration.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    backgroundColor: const Color(0xFF171717),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF6B00),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Full Name
                  _buildLabel('Full Name'),
                  TextFormField(
                    controller: _nameController,
                    enabled: _isEditing,
                    decoration: _inputDecoration(
                      hint: 'Enter your full name',
                      icon: Icons.badge_outlined,
                      isEditing: _isEditing,
                    ),
                    validator: (val) {
                      if (_isEditing && (val == null || val.trim().isEmpty)) {
                        return 'Full name cannot be empty';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Email Address
                  _buildLabel('Email Address'),
                  TextFormField(
                    controller: _emailController,
                    enabled: _isEditing,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration(
                      hint: 'name@example.com',
                      icon: Icons.email_outlined,
                      isEditing: _isEditing,
                    ),
                    validator: (val) {
                      if (_isEditing && val != null && val.trim().isNotEmpty) {
                        if (!val.contains('@') || !val.contains('.')) {
                          return 'Please enter a valid email address';
                        }
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Mobile Number
                  _buildLabel('Mobile Number'),
                  TextFormField(
                    controller: _phoneController,
                    enabled: _isEditing,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration(
                      hint: '10-digit mobile number',
                      icon: Icons.phone_outlined,
                      isEditing: _isEditing,
                    ),
                    validator: (val) {
                      if (_isEditing && (val == null || val.trim().isEmpty)) {
                        return 'Mobile number is required for account authentication';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Date of Birth
                  _buildLabel('Date of Birth'),
                  InkWell(
                    onTap: _isEditing ? _selectDate : null,
                    borderRadius: BorderRadius.circular(14),
                    child: IgnorePointer(
                      ignoring: true,
                      child: TextFormField(
                        controller: _dobController,
                        enabled: _isEditing,
                        decoration: _inputDecoration(
                          hint: 'DD/MM/YYYY',
                          icon: Icons.calendar_today_outlined,
                          isEditing: _isEditing,
                          suffixIcon: Icons.arrow_drop_down_rounded,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Gender
                  _buildLabel('Gender'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: _isEditing
                          ? Colors.white
                          : const Color(0xFFF7F7F7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _isEditing
                            ? const Color(0xFFEDEDED)
                            : const Color(0xFFEDEDED),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedGender,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF6B6B6B),
                        ),
                        items: _genderOptions.map((g) {
                          return DropdownMenuItem<String>(
                            value: g,
                            child: Text(
                              g,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: _isEditing
                                    ? const Color(0xFF171717)
                                    : const Color(0xFF555555),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: _isEditing
                            ? (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedGender = val;
                                    _onFieldChanged();
                                  });
                                }
                              }
                            : null,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Save Changes Button (Visible when editing)
                  if (_isEditing)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B00),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Save Changes',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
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
            child: body,
          ),
        ),
      );
    }

    return body;
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF171717),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    required bool isEditing,
    IconData? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: const Color(0xFFAAAAAA),
        fontSize: 13.5,
      ),
      filled: true,
      fillColor: isEditing ? Colors.white : const Color(0xFFF7F7F7),
      prefixIcon: Icon(icon, color: const Color(0xFF888888), size: 18),
      suffixIcon: suffixIcon != null
          ? Icon(suffixIcon, color: const Color(0xFF6B6B6B), size: 20)
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isEditing ? const Color(0xFFEDEDED) : const Color(0xFFEDEDED),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFFF6B00), width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
