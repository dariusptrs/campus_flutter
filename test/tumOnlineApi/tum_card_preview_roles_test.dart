import 'package:campus_flutter/dev/tum_card_preview.dart' as preview;
import 'package:campus_flutter/tumCardComponent/views/tum_card_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Separate file on purpose: the preview's main() can only boot once per
// test isolate (EasyLocalization/asset loading), so each scenario file
// starts the preview exactly once.
void main() {
  testWidgets('preview opens the real sheet for each role, with barcodes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await preview.main();
    await tester.pumpAndSettle();

    final toggle = find.byType(SegmentedButton<TumCardKind>);
    const organisation =
        'TUM School of Computation, Information and Technology';
    const studentBarcode = '0012345678';
    const personalBarcode = '0087654321';

    // Not pumpAndSettle: the VALID badge animates for as long as it shows.
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> openSheet() async {
      await tester.tap(find.text('Open TUM Card'));
      await settle();
      // The sheet's own header, as in the app.
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.textContaining('last updated'), findsOneWidget);
    }

    Future<void> closeSheet() async {
      await tester.tap(find.byIcon(Icons.close));
      await settle();
      expect(find.text('Library Barcode'), findsNothing);
    }

    Future<void> selectRole(String from, String to) async {
      await tester.tap(find.text(from).first);
      await settle();
      await tester.tap(find.text(to).last);
      await settle();
    }

    // Student only: no toggle.
    await openSheet();
    expect(find.text('StudentCard'), findsOneWidget);
    expect(find.text('Max Mustermann'), findsOneWidget);
    expect(find.text('Informatik (B.Sc.)'), findsOneWidget);
    expect(find.text(studentBarcode), findsOneWidget);
    expect(toggle, findsNothing);
    expect(find.textContaining('Valid until'), findsOneWidget);
    await closeSheet();

    // Employee only: no end date, so even the "expired" scenario is valid.
    await selectRole('student', 'employee');
    await openSheet();
    expect(find.text('PersonalCard'), findsOneWidget);
    expect(find.text('StudentCard'), findsNothing);
    expect(find.text(organisation), findsOneWidget);
    expect(find.text(personalBarcode), findsOneWidget);
    expect(find.textContaining('Valid until'), findsNothing);
    expect(find.text('VALID'), findsOneWidget);
    expect(toggle, findsNothing);
    expect(tester.takeException(), isNull);
    await closeSheet();

    // Both: the StudentCard first, the PersonalCard one tap away, each with
    // its own barcode.
    await selectRole('employee', 'both');
    await openSheet();
    expect(toggle, findsOneWidget);
    expect(find.text('StudentCard'), findsOneWidget);
    expect(find.text(studentBarcode), findsOneWidget);
    expect(find.text(organisation), findsNothing);

    await tester.tap(find.text('Employee'));
    await settle();
    expect(find.text('PersonalCard'), findsOneWidget);
    expect(find.text('StudentCard'), findsNothing);
    expect(find.text(organisation), findsOneWidget);
    expect(find.text(personalBarcode), findsOneWidget);
    expect(find.text(studentBarcode), findsNothing);
    expect(find.textContaining('Valid until'), findsNothing);

    await tester.tap(find.text('Student'));
    await settle();
    expect(find.text('StudentCard'), findsOneWidget);
    expect(find.text(studentBarcode), findsOneWidget);
    expect(find.textContaining('Valid until'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
