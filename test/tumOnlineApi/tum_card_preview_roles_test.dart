import 'package:campus_flutter/dev/tum_card_preview.dart' as preview;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Separate file on purpose: the preview's main() can only boot once per
// test isolate (EasyLocalization/asset loading), so each scenario file
// starts the preview exactly once.
void main() {
  testWidgets('synthetic preview shows employee and dual-role cards', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await preview.main();
    await tester.pumpAndSettle();

    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Employee'), findsNothing);
    expect(find.textContaining('Valid until'), findsOneWidget);

    Future<void> selectRole(String from, String to) async {
      await tester.tap(find.text(from).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(to).last);
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Employee-only: no end date, so even the "expired" scenario is valid.
    await selectRole('student', 'employee');
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('Student'), findsNothing);
    expect(find.text('DEMO Chair of Software Engineering'), findsOneWidget);
    expect(find.textContaining('Valid until'), findsNothing);
    expect(find.text('VALID'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await selectRole('employee', 'both');
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('DEMO Chair of Software Engineering'), findsOneWidget);
    expect(find.textContaining('Valid until'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
