import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/app.dart';

void main() {
  for (final (code, title) in [
    ('en', 'Household Monitor'),
    ('pl', 'Monitor domowy'),
  ]) {
    testWidgets('starts in $code', (tester) async {
      await tester.pumpWidget(HouseholdApp(locale: Locale(code)));
      expect(find.text(title), findsOneWidget);
    });
  }
}
