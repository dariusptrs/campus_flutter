import 'package:campus_flutter/dev/tum_card_preview.dart' as preview;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'synthetic preview shows invalid states and preserves the valid animation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await preview.main();
      await tester.pumpAndSettle();

      // Not pumpAndSettle: the VALID badge animates for as long as it shows.
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      Future<void> openSheet() async {
        await tester.tap(find.text('Open TUM Card'));
        await settle();
      }

      Future<void> closeSheet() async {
        await tester.tap(find.byIcon(Icons.close));
        await settle();
      }

      await openSheet();
      expect(find.text('Expired'), findsOneWidget);
      expect(find.text('VALID'), findsNothing);
      expect(tester.takeException(), isNull);
      await closeSheet();

      for (final scenario in [
        ('current', 'VALID'),
        ('notYetValid', 'Not yet valid'),
        ('invalid', 'Invalid validity dates'),
      ]) {
        final selected = scenario.$1 == 'current'
            ? 'expired'
            : scenario.$1 == 'notYetValid'
            ? 'current'
            : 'notYetValid';
        await tester.tap(find.text(selected).first);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text(scenario.$1).last);
        await tester.pump(const Duration(milliseconds: 300));
        await openSheet();
        expect(find.text(scenario.$2), findsOneWidget);
        if (scenario.$1 != 'current') expect(find.text('VALID'), findsNothing);
        expect(tester.takeException(), isNull);
        await closeSheet();
      }
    },
  );
}
