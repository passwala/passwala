/// Small display helpers for data coming from the Passwala server.
class Fmt {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static DateTime? parse(Object? iso) =>
      iso == null ? null : DateTime.tryParse(iso.toString())?.toLocal();

  /// 12 Dec 2026
  static String date(DateTime? d) =>
      d == null ? '-' : '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// 4:05 PM
  static String time(DateTime? d) {
    if (d == null) return '-';
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// ₹1,250 or ₹99.50
  static String rupees(Object? value) {
    final n = num.tryParse(value?.toString() ?? '') ?? 0;
    final whole = n.truncate();
    final paise = ((n - whole) * 100).round();
    final digits = whole.abs().toString();
    final buf = StringBuffer();
    // Indian grouping: last 3 digits, then groups of 2.
    if (digits.length <= 3) {
      buf.write(digits);
    } else {
      final head = digits.substring(0, digits.length - 3);
      final tail = digits.substring(digits.length - 3);
      for (var i = 0; i < head.length; i++) {
        buf.write(head[i]);
        if ((head.length - i - 1) % 2 == 0 && i != head.length - 1) {
          buf.write(',');
        }
      }
      buf.write(',$tail');
    }
    final sign = n < 0 ? '-' : '';
    return paise == 0
        ? '$sign₹$buf'
        : '$sign₹$buf.${paise.abs().toString().padLeft(2, '0')}';
  }

  static double toDouble(Object? v) =>
      double.tryParse(v?.toString() ?? '') ?? 0;
}
