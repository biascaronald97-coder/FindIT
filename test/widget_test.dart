import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:findit/main.dart';
import 'package:findit/services/local_app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('splash screen automatically opens the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(FindItApp(store: LocalAppStore()));

    expect(
      find.text('Lost something? Let’s help you find it.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to FindIT'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Recently reported'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recently reported'), findsOneWidget);
  });

  testWidgets('student can save a lost-item report', (
    WidgetTester tester,
  ) async {
    final store = LocalAppStore();
    await tester.pumpWidget(FindItApp(store: store));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('I lost something'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('I lost something'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Blue water bottle');
    await tester.enterText(
      fields.at(1),
      'Blue steel bottle with a campus sticker',
    );
    await tester.enterText(fields.at(2), 'Main library');
    await tester.ensureVisible(find.text('Save report'));
    await tester.tap(find.text('Save report'));
    await tester.pumpAndSettle();

    expect(store.reports, hasLength(1));
    expect(store.reports.single.name, 'Blue water bottle');
    expect(find.text('Lost item report saved.'), findsOneWidget);
  });
}
