import 'package:flutter_test/flutter_test.dart';
import 'package:passwala_vendor/core/utils/id_validators.dart';

/// Makes a 12-digit number with a correct Verhoeff check digit.
String _validAadhaar(String first11) {
  for (var d = 0; d <= 9; d++) {
    if (IdValidators.verhoeffValid('$first11$d')) return '$first11$d';
  }
  throw StateError('no check digit');
}

void main() {
  group('mobile', () {
    test('accepts a 10-digit number starting 6-9', () {
      expect(IdValidators.mobile('9876501234'), isNull);
      expect(IdValidators.mobile('98765 01234'), isNull);
    });
    test('rejects wrong length, bad start, repeated digits', () {
      expect(IdValidators.mobile('98765'), isNotNull);
      expect(IdValidators.mobile('5876501234'), isNotNull);
      expect(IdValidators.mobile('9999999999'), isNotNull);
      expect(IdValidators.mobile(''), isNotNull);
    });
  });

  group('aadhaar', () {
    test('Verhoeff check digit decides validity', () {
      final good = _validAadhaar('23456789012');
      expect(IdValidators.aadhaar(good), isNull);
      final last = int.parse(good[11]);
      final bad = good.substring(0, 11) + ((last + 1) % 10).toString();
      expect(IdValidators.aadhaar(bad), isNotNull);
    });
    test('formatted input with spaces is accepted', () {
      final good = _validAadhaar('34567890123');
      final spaced =
          '${good.substring(0, 4)} ${good.substring(4, 8)} ${good.substring(8)}';
      expect(IdValidators.aadhaar(spaced), isNull);
    });
    test('rejects short numbers and a leading 0 or 1', () {
      expect(IdValidators.aadhaar('1234'), isNotNull);
      expect(IdValidators.aadhaar(_validAadhaar('12345678901')), isNotNull);
      expect(IdValidators.aadhaar(_validAadhaar('01234567890')), isNotNull);
    });
  });

  group('gst', () {
    test('accepts a real-format GSTIN with the right check character', () {
      const first14 = '24ABCDE1234F1Z';
      final gst = first14 + IdValidators.gstCheckChar(first14);
      expect(IdValidators.optionalGst(gst), isNull);
      expect(IdValidators.optionalGst(gst.toLowerCase()), isNull);
    });
    test('known published GSTIN passes', () {
      expect(IdValidators.optionalGst('27AAPFU0939F1ZV'), isNull);
    });
    test('wrong check character, format or state code fails', () {
      expect(IdValidators.optionalGst('27AAPFU0939F1ZA'), isNotNull);
      expect(IdValidators.optionalGst('27AAPFU0939F1Z'), isNotNull);
      expect(IdValidators.optionalGst('99AAPFU0939F1ZV'), isNotNull);
    });
    test('is optional', () {
      expect(IdValidators.optionalGst(''), isNull);
    });
  });

  group('licence', () {
    test('optional, 5-25 letters/digits with at least one digit', () {
      expect(IdValidators.optionalLicence(''), isNull);
      expect(IdValidators.optionalLicence('PII/AHM/2024/12345'), isNull);
      expect(IdValidators.optionalLicence('ABC'), isNotNull);
      expect(IdValidators.optionalLicence('ABCDEFG'), isNotNull);
      expect(IdValidators.optionalLicence('AB 12345'), isNotNull);
    });
  });

  test('Aadhaar formatter groups digits in fours', () {
    final f = AadhaarInputFormatter();
    final out = f.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '1234567890123456'),
    );
    expect(out.text, '1234 5678 9012');
  });
}
