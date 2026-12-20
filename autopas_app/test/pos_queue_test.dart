import 'package:autopas_app/core/theme.dart';
import 'package:autopas_app/core/widgets.dart';
import 'package:autopas_app/features/pos/pos_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('POS unlock P1 -> P2 omzet -> P3 -> P3b walk-in appears',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAutoPasTheme(),
          home: const AutoPasPosApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final d in ['1', '2', '3', '4', '5', '6']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();

    expect(find.text('Rp 1.485.000'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(AutoPasBottomNav),
      matching: find.text('Antrian'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Terima Mobil'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p3b_name')),
        matching: find.byType(TextField),
      ),
      'Pak Anton',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p3b_wa')),
        matching: find.byType(TextField),
      ),
      '082199998888',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p3b_plate')),
        matching: find.byType(TextField),
      ),
      'N 1999 AA',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p3b_odo')),
        matching: find.byType(TextField),
      ),
      '50000',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p3b_model')),
        matching: find.byType(TextField),
      ),
      'Avanza',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p3b_complaint')),
        matching: find.byType(TextField),
      ),
      'Ganti oli',
    );

    await tester.scrollUntilVisible(
      find.text('Masukkan Antrian'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Masukkan Antrian'));
    await tester.pumpAndSettle();

    expect(find.text('N 1999 AA'), findsOneWidget);
  });
}
