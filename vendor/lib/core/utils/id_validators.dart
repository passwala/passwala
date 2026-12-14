import 'package:flutter/services.dart';

/// Checks for Indian sign-up details, following the real formats:
/// mobile (10 digits, starts 6-9), Aadhaar (12 digits + Verhoeff check
/// digit), GSTIN (15 characters + mod-36 check character), licence numbers.
class IdValidators {
  IdValidators._();

  static String digitsOnly(String s) => s.replaceAll(RegExp(r'\D'), '');

  /// Shop no., building and street: at least 5 characters.
  static String? addressLine(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter your business address';
    if (s.length < 5) return 'Add shop no., building and street';
    return null;
  }

  static String? city(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter your city';
    if (!RegExp(r"^[A-Za-z][A-Za-z .'-]{1,59}$").hasMatch(s)) {
      return 'Use letters only';
    }
    return null;
  }

  static String? optionalState(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return null;
    if (!RegExp(r'^[A-Za-z][A-Za-z .&-]{1,59}$').hasMatch(s)) {
      return 'Use letters only';
    }
    return null;
  }

  /// Indian PIN code: 6 digits, never starting with 0.
  static String? pincode(String? v) {
    final s = digitsOnly(v ?? '');
    if (s.isEmpty) return 'Enter the PIN code';
    if (s.length != 6) return 'PIN code must be 6 digits';
    if (s.startsWith('0')) return 'PIN codes do not start with 0';
    return null;
  }

  static String? name(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter your full name';
    if (s.length < 3) return 'Name is too short';
    if (!RegExp(r"^[A-Za-z][A-Za-z .']+$").hasMatch(s)) {
      return 'Use letters only';
    }
    return null;
  }

  static String? mobile(String? v) {
    final s = digitsOnly(v ?? '');
    if (s.isEmpty) return 'Enter your mobile number';
    if (s.length != 10) return 'Mobile number must be 10 digits';
    if (!RegExp(r'^[6-9]').hasMatch(s)) {
      return 'Indian mobile numbers start with 6, 7, 8 or 9';
    }
    if (RegExp(r'^(\d)\1{9}$').hasMatch(s)) return 'Enter a real mobile number';
    return null;
  }

  static String? optionalEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return null;
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(s)) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? businessName(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter the name customers will see';
    if (s.length < 3) return 'Name is too short';
    return null;
  }

  // ---------- Aadhaar ----------

  static const _d = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
  ];
  static const _p = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
  ];

  /// True when the Verhoeff check digit of [digits] is right.
  static bool verhoeffValid(String digits) {
    var c = 0;
    final rev = digits.split('').reversed.map(int.parse).toList();
    for (var i = 0; i < rev.length; i++) {
      c = _d[c][_p[i % 8][rev[i]]];
    }
    return c == 0;
  }

  static String? aadhaar(String? v) {
    final s = digitsOnly(v ?? '');
    if (s.isEmpty) return 'Enter your Aadhaar number';
    if (s.length != 12) return 'Aadhaar number must be 12 digits';
    if (s[0] == '0' || s[0] == '1') {
      return 'Aadhaar numbers do not start with 0 or 1';
    }
    if (!verhoeffValid(s)) return 'This Aadhaar number is not valid';
    return null;
  }

  // ---------- GSTIN ----------

  static const _gstChars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  static String gstCheckChar(String first14) {
    var sum = 0;
    for (var i = 0; i < 14; i++) {
      final value = _gstChars.indexOf(first14[i]);
      final product = value * (i.isEven ? 1 : 2);
      sum += product ~/ 36 + product % 36;
    }
    return _gstChars[(36 - sum % 36) % 36];
  }

  static String? optionalGst(String? v) {
    final s = (v ?? '').trim().toUpperCase();
    if (s.isEmpty) return null;
    if (s.length != 15) return 'GST number must be 15 characters';
    if (!RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$').hasMatch(s)) {
      return 'Check the GST format, e.g. 24ABCDE1234F1Z5';
    }
    final state = int.parse(s.substring(0, 2));
    if (state < 1 || state > 38) {
      return 'The first 2 digits must be a state code';
    }
    if (gstCheckChar(s.substring(0, 14)) != s[14]) {
      return 'This GST number is not valid';
    }
    return null;
  }

  // ---------- Licence ----------

  static String? optionalLicence(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return null;
    if (s.length < 5 || s.length > 25) {
      return 'Licence number is 5 to 25 characters';
    }
    if (!RegExp(r'^[A-Za-z0-9/\-]+$').hasMatch(s)) {
      return 'Use letters, numbers, / or - only';
    }
    if (!RegExp(r'\d').hasMatch(s)) return 'Licence number must contain digits';
    return null;
  }
}

/// Shows an Aadhaar number as 1234 5678 9012 while typing.
class AadhaarInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = IdValidators.digitsOnly(newValue.text);
    final cut = digits.length > 12 ? digits.substring(0, 12) : digits;
    final b = StringBuffer();
    for (var i = 0; i < cut.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(cut[i]);
    }
    final text = b.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Upper-cases letters as they are typed (for GST numbers).
class UpperCaseInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
