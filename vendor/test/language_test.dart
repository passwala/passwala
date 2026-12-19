import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:passwala_vendor/core/i18n/app_i18n.dart';
import 'package:passwala_vendor/features/settings/data/models/vendor_security_settings.dart';

void main() {
  test('tr translates known strings and keeps unknown ones', () {
    expect(tr('Orders', AppLanguage.english), 'Orders');
    expect(tr('Orders', AppLanguage.hindi), 'ऑर्डर');
    expect(tr('Orders', AppLanguage.gujarati), 'ઓર્ડર');
    expect(tr('Totally unknown sentence', AppLanguage.gujarati),
        'Totally unknown sentence');
  });

  test('tr handles counts, colons and required stars', () {
    expect(tr('Orders (3)', AppLanguage.gujarati), 'ઓર્ડર (3)');
    expect(tr('Language: x', AppLanguage.hindi), 'भाषा: x');
    expect(tr('Mobile Number *', AppLanguage.hindi), 'मोबाइल नंबर *');
  });

  testWidgets('Text redraws when the scope language changes', (tester) async {
    Widget app(AppLanguage l) => LanguageScope(
      language: l,
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Text('Home'),
      ),
    );
    await tester.pumpWidget(app(AppLanguage.english));
    expect(find.text('Home'), findsOneWidget);
    await tester.pumpWidget(app(AppLanguage.gujarati));
    expect(find.text('હોમ'), findsOneWidget);
    await tester.pumpWidget(app(AppLanguage.hindi));
    expect(find.text('होम'), findsOneWidget);
  });
}
