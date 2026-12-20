import 'package:autopas_app/core/theme.dart';
import 'package:autopas_app/features/pos/pos_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('P8 -> P10 add service appears under Jasa, P9 shows overdue',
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

    // Open Katalog (P8) -> Tambah (P10)
    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Tambah'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_name')),
        matching: find.byType(TextField),
      ),
      'Spooring 3D',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_sku')),
        matching: find.byType(TextField),
      ),
      'SVC-SP-03',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_price')),
        matching: find.byType(TextField),
      ),
      '120000',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_duration')),
        matching: find.byType(TextField),
      ),
      '45',
    );

    await tester.scrollUntilVisible(
      find.text('Simpan ke Katalog'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Simpan ke Katalog'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Jasa ('));
    await tester.pumpAndSettle();
    expect(find.text('Spooring 3D'), findsOneWidget);

    // Open Laporan (P9) -> Perlu Diingatkan
    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Perlu Diingatkan'));
    await tester.pumpAndSettle();
    expect(find.text('N 1089 YZ'), findsOneWidget);
  });
}
